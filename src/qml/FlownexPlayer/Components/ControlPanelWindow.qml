/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.flownexplayer
import org.kde.flownexplayer.settings
import org.kde.flownexplayer.utilities

Loader {
    id: root

    required property MpvVideo m_mpv
    property Window parentWindow: null
    readonly property bool isOpen: active && item ? item.visible : false

    function toggle() : void {
        if (!root.active) {
            root.active = true
            root.loaded.connect(function() {
                root.showWindow()
            })
            return
        }
        const win = root.item as Window
        if (!win) {
            return
        }
        if (win.visible) {
            win.visible = false
        } else {
            root.showWindow()
        }
    }

    function showWindow() : void {
        const win = root.item as Window
        if (!win) {
            return
        }
        if (!win.positionedOnce && root.parentWindow) {
            win.x = Math.round(root.parentWindow.x + Math.max(20, (root.parentWindow.width - win.width) / 2))
            win.y = Math.round(root.parentWindow.y + Math.max(20, (root.parentWindow.height - win.height) / 2))
            win.positionedOnce = true
        }
        win.syncAllFromMpv()
        win.visible = true
        win.raise()
        win.requestActivate()
    }

    function closeWindow() : void {
        if (root.item) {
            root.item.visible = false
        }
    }

    active: false
    asynchronous: true
    sourceComponent: Window {
        id: controlWindow

        property bool positionedOnce: false
        property bool pinned: true
        property int currentTab: 0
        property real panelOpacity: Math.max(0.25, Math.min(1.0, GeneralSettings.controlPanelOpacity))

        // Audio EQ state
        property bool eqEnabled: false
        property int wavVolume: 100
        property var eqGains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
        readonly property var eqLabels: ["60", "170", "310", "600", "1K", "3K", "6K", "12K", "14K", "16K"]
        readonly property var eqFrequencies: [60, 170, 310, 600, 1000, 3000, 6000, 12000, 14000, 16000]
        readonly property var eqPresets: [
            { name: "(Default)",   gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
            { name: "Flat",        gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
            { name: "Rock",        gains: [5, 4, 3, 1, -1, -1, 1, 3, 4, 5] },
            { name: "Pop",         gains: [-1, 2, 4, 5, 3, 0, -1, -1, 1, 2] },
            { name: "Classical",   gains: [4, 3, 2, 1, 0, 0, 1, 2, 3, 4] },
            { name: "Jazz",        gains: [3, 2, 1, 2, -1, -1, 0, 2, 3, 4] },
            { name: "Bass Boost",  gains: [7, 6, 4, 2, 0, 0, 0, 0, 0, 0] },
            { name: "Vocal",       gains: [-2, -1, 1, 3, 4, 4, 2, 0, -1, -2] },
            { name: "Club",        gains: [0, 0, 2, 4, 4, 4, 2, 0, 0, 0] },
            { name: "Soft",        gains: [2, 1, 0, -1, 0, 2, 4, 5, 6, 6] }
        ]

        // Video state
        property int vidBrightness: 0
        property int vidContrast: 0
        property int vidSaturation: 0
        property int vidGamma: 0
        property int vidHue: 0
        property bool vidDeinterlace: false
        property real vidZoom: 0.0

        // Subtitle state
        property bool subVisible: true
        property real subDelay: 0.0
        property int subPos: 100
        property real subScale: 1.0

        // Playback state
        property real playSpeed: 1.0
        property bool loopFileEnabled: false
        property string loopAText: "--"
        property string loopBText: "--"

        width: 400
        height: 272
        minimumWidth: 400
        minimumHeight: 272
        maximumWidth: 400
        maximumHeight: 272
        visible: false
        color: "transparent"
        transientParent: root.parentWindow
        title: KI18n.i18nc("@title:window", "Control Panel")
        flags: Qt.Window | Qt.FramelessWindowHint | (controlWindow.pinned ? Qt.WindowStaysOnTopHint : 0)

        function setEqBand(index: int, db: real) : void {
            const next = controlWindow.eqGains.slice()
            next[index] = Math.round(db)
            controlWindow.eqGains = next
            controlWindow.applyAudioFilters()
        }

        function applyPreset(presetIndex: int) : void {
            if (presetIndex < 0 || presetIndex >= controlWindow.eqPresets.length) {
                return
            }
            controlWindow.eqGains = controlWindow.eqPresets[presetIndex].gains.slice()
            controlWindow.applyAudioFilters()
        }

        function applyAudioFilters() : void {
            const filters = []
            if (controlWindow.eqEnabled) {
                const entries = []
                for (let i = 0; i < controlWindow.eqFrequencies.length; ++i) {
                    entries.push(`entry(${controlWindow.eqFrequencies[i]},${controlWindow.eqGains[i]})`)
                }
                filters.push(`lavfi=[firequalizer=gain_entry='${entries.join(";")}']`)
            }
            if (controlWindow.wavVolume !== 100) {
                const factor = Math.max(0.0, controlWindow.wavVolume / 100.0).toFixed(2)
                filters.push(`volume=${factor}`)
            }
            root.m_mpv.setProperty(MpvProperties.AudioFilters, filters.join(","))
        }

        function syncAllFromMpv() : void {
            const b = parseInt(root.m_mpv.getProperty(MpvProperties.Brightness))
            controlWindow.vidBrightness = isNaN(b) ? 0 : b
            const c = parseInt(root.m_mpv.getProperty(MpvProperties.Contrast))
            controlWindow.vidContrast = isNaN(c) ? 0 : c
            const s = parseInt(root.m_mpv.getProperty(MpvProperties.Saturation))
            controlWindow.vidSaturation = isNaN(s) ? 0 : s
            const g = parseInt(root.m_mpv.getProperty(MpvProperties.Gamma))
            controlWindow.vidGamma = isNaN(g) ? 0 : g
            const h = parseInt(root.m_mpv.getProperty(MpvProperties.Hue))
            controlWindow.vidHue = isNaN(h) ? 0 : h
            controlWindow.vidDeinterlace = Boolean(root.m_mpv.getProperty(MpvProperties.Deinterlace))
            const z = parseFloat(root.m_mpv.getProperty(MpvProperties.VideoZoom))
            controlWindow.vidZoom = isNaN(z) ? 0.0 : z

            const sv = root.m_mpv.getProperty(MpvProperties.SubtitleVisibility)
            controlWindow.subVisible = (sv === undefined || sv === null) ? true : Boolean(sv)
            const sd = parseFloat(root.m_mpv.getProperty(MpvProperties.SubtitleDelay))
            controlWindow.subDelay = isNaN(sd) ? 0.0 : sd
            const sp = parseInt(root.m_mpv.getProperty(MpvProperties.SubtitlePosition))
            controlWindow.subPos = isNaN(sp) ? 100 : sp
            const sc = parseFloat(root.m_mpv.getProperty(MpvProperties.SubtitleScale))
            controlWindow.subScale = isNaN(sc) ? 1.0 : sc

            const spd = parseFloat(root.m_mpv.playbackSpeed)
            controlWindow.playSpeed = isNaN(spd) ? 1.0 : spd
            const lf = root.m_mpv.getProperty(MpvProperties.LoopFile)
            controlWindow.loopFileEnabled = (lf === "inf" || lf === true)

            const la = root.m_mpv.getProperty(MpvProperties.ABLoopA)
            const lb = root.m_mpv.getProperty(MpvProperties.ABLoopB)
            controlWindow.loopAText = (la !== undefined && la !== null && la !== "no" && !isNaN(parseFloat(la)))
                                      ? MiscUtils.formatTime(parseFloat(la))
                                      : "--"
            controlWindow.loopBText = (lb !== undefined && lb !== null && lb !== "no" && !isNaN(parseFloat(lb)))
                                      ? MiscUtils.formatTime(parseFloat(lb))
                                      : "--"
        }

        component PanelHorizontalSlider: Slider {
            id: hSlider

            property real resetValue: 0
            property color fillColor: "#1E88E5"

            signal userAdjusted(real newValue)

            implicitHeight: 20
            leftPadding: 4
            rightPadding: 4
            wheelEnabled: true
            hoverEnabled: true
            focusPolicy: Qt.NoFocus

            background: Item {
                x: hSlider.leftPadding
                y: Math.round((hSlider.height - height) / 2)
                width: hSlider.availableWidth
                height: 2

                Rectangle {
                    anchors.fill: parent
                    color: "#141414"
                }

                Rectangle {
                    width: Math.max(0, Math.min(1, hSlider.position)) * parent.width
                    height: parent.height
                    color: hSlider.fillColor
                }
            }

            handle: Rectangle {
                x: hSlider.leftPadding + hSlider.visualPosition * (hSlider.availableWidth - width)
                y: Math.round((hSlider.height - height) / 2)
                width: 9
                height: 9
                radius: width / 2
                color: ThemeResolver.white
                border.width: hSlider.hovered || hSlider.pressed ? 1 : 0
                border.color: "#141414"
            }

            onMoved: hSlider.userAdjusted(hSlider.value)

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.MiddleButton
                onClicked: {
                    hSlider.value = hSlider.resetValue
                    hSlider.userAdjusted(hSlider.resetValue)
                }
            }
        }

        Item {
            id: panelRoot

            anchors.fill: parent
            opacity: controlWindow.panelOpacity

            Rectangle {
                anchors.fill: parent
                color: "#333333"
                radius: 0
                border.width: 1
                border.color: ThemeResolver.black

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    color: "transparent"
                    border.width: 1
                    border.color: "#4A4A4A"
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 2
                spacing: 0

                // Title Bar (draggable + yellow opacity slider + pin + close)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    color: ThemeResolver.gray900

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton
                        onPressed: controlWindow.startSystemMove()
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: ThemeResolver.black
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 6
                        spacing: 8

                        Text {
                            text: KI18n.i18nc("@title:window", "Control Panel")
                            color: ThemeResolver.white
                            font.pixelSize: 12
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        // Yellow Opacity Setter
                        Slider {
                            id: opacitySlider

                            from: 0.25
                            to: 1.0
                            stepSize: 0.05
                            value: controlWindow.panelOpacity
                            implicitWidth: 72
                            implicitHeight: 16
                            leftPadding: 0
                            rightPadding: 0
                            wheelEnabled: true
                            hoverEnabled: true
                            focusPolicy: Qt.NoFocus

                            handle: Item { visible: false }

                            background: Item {
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 2
                                    color: "#141414"
                                }

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(0, Math.min(1, opacitySlider.position)) * parent.width
                                    height: 2
                                    color: ThemeResolver.accent
                                }

                                Rectangle {
                                    x: Math.max(0, Math.min(1, opacitySlider.position)) * (parent.width - width)
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 14
                                    height: 8
                                    radius: 4
                                    color: ThemeResolver.white
                                }
                            }

                            onMoved: {
                                controlWindow.panelOpacity = value
                                GeneralSettings.controlPanelOpacity = value
                                GeneralSettings.save()
                            }

                            ToolTip.text: KI18n.i18nc("@info:tooltip", "Opacity: %1%", Math.round(opacitySlider.value * 100))
                            ToolTip.visible: opacitySlider.hovered || opacitySlider.pressed
                            ToolTip.delay: 200
                        }

                        // Pin button
                        Item {
                            Layout.preferredWidth: 22
                            Layout.preferredHeight: 22

                            Rectangle {
                                anchors.fill: parent
                                color: pinMouse.pressed
                                       ? ThemeResolver.surfacePressed
                                       : (pinMouse.containsMouse ? ThemeResolver.surfaceHover : "transparent")
                            }

                            FlownexIcon {
                                anchors.centerIn: parent
                                width: 11
                                height: 11
                                source: "qrc:/flownex-icons/pin_left.svg"
                                color: controlWindow.pinned
                                       ? ThemeResolver.accent
                                       : (pinMouse.containsMouse ? ThemeResolver.white : ThemeResolver.muted)
                            }

                            MouseArea {
                                id: pinMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: controlWindow.pinned = !controlWindow.pinned
                            }
                        }

                        // Close button
                        Item {
                            Layout.preferredWidth: 22
                            Layout.preferredHeight: 22

                            Rectangle {
                                anchors.fill: parent
                                color: closeMouse.pressed
                                       ? ThemeResolver.surfacePressed
                                       : (closeMouse.containsMouse ? ThemeResolver.surfaceHover : "transparent")
                            }

                            FlownexIcon {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                source: "qrc:/flownex-icons/close.svg"
                                color: closeMouse.containsMouse ? ThemeResolver.white : ThemeResolver.muted
                            }

                            MouseArea {
                                id: closeMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: controlWindow.visible = false
                            }
                        }
                    }
                }

                // 4 Flat PotPlayer Tabs
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Layout.preferredHeight: 28
                    Layout.minimumHeight: 28
                    Layout.maximumHeight: 28
                    spacing: 0

                    Repeater {
                        model: [
                            KI18n.i18nc("@title:tab", "Audio"),
                            KI18n.i18nc("@title:tab", "Video"),
                            KI18n.i18nc("@title:tab", "Subtitle"),
                            KI18n.i18nc("@title:tab", "Playback")
                        ]

                        delegate: Item {
                            id: tabItem

                            required property int index
                            required property string modelData
                            readonly property bool active: controlWindow.currentTab === index

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Rectangle {
                                anchors.fill: parent
                                color: tabItem.active
                                       ? "#333333"
                                       : (tabMouse.containsMouse ? "#2B2B2B" : "#242424")
                            }

                            Rectangle {
                                visible: tabItem.index > 0
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 1
                                color: ThemeResolver.black
                            }

                            Rectangle {
                                visible: !tabItem.active
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: ThemeResolver.black
                            }

                            Text {
                                anchors.centerIn: parent
                                text: tabItem.modelData
                                font.pixelSize: 12
                                color: tabItem.active
                                       ? ThemeResolver.white
                                       : (tabMouse.containsMouse ? ThemeResolver.textSecondary : ThemeResolver.muted)
                            }

                            MouseArea {
                                id: tabMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    controlWindow.currentTab = tabItem.index
                                    controlWindow.syncAllFromMpv()
                                }
                            }
                        }
                    }
                }

                // Tab Stack
                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    currentIndex: controlWindow.currentTab

                    // TAB 0: AUDIO (Equalizer + VOL MST/WAV)
                    Item {
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                spacing: 8

                                // Top EQ row: Equalizer checkbox + Preset ComboBox + Preset button
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    FlatCheckBox {
                                        id: eqCheckBox

                                        text: KI18n.i18nc("@option:check", "Equalizer")
                                        checked: controlWindow.eqEnabled
                                        onToggled: {
                                            controlWindow.eqEnabled = checked
                                            controlWindow.applyAudioFilters()
                                        }
                                    }

                                    ComboBox {
                                        id: eqPresetCombo

                                        Layout.fillWidth: true
                                        implicitHeight: 22
                                        model: controlWindow.eqPresets.map(p => p.name)
                                        focusPolicy: Qt.NoFocus

                                        contentItem: Text {
                                            leftPadding: 8
                                            rightPadding: 20
                                            text: eqPresetCombo.displayText
                                            font.pixelSize: 11
                                            color: ThemeResolver.textSecondary
                                            verticalAlignment: Text.AlignVCenter
                                            elide: Text.ElideRight
                                        }

                                        indicator: FlownexIcon {
                                            x: eqPresetCombo.width - width - 6
                                            y: Math.round((eqPresetCombo.height - height) / 2)
                                            width: 8
                                            height: 5
                                            source: "qrc:/flownex-icons/chevron_down.svg"
                                            color: ThemeResolver.muted
                                        }

                                        background: Rectangle {
                                            color: eqPresetCombo.hovered ? ThemeResolver.buttonHover : ThemeResolver.buttonSurface
                                            radius: ThemeResolver.smallRadius
                                            border.width: 1
                                            border.color: ThemeResolver.buttonBorder
                                        }

                                        popup: Popup {
                                            y: eqPresetCombo.height
                                            width: eqPresetCombo.width
                                            padding: 2
                                            background: Rectangle {
                                                color: ThemeResolver.menuBackground
                                                border.width: 1
                                                border.color: ThemeResolver.black
                                            }
                                            contentItem: ListView {
                                                clip: true
                                                implicitHeight: Math.min(180, contentHeight)
                                                model: eqPresetCombo.popup.visible ? eqPresetCombo.delegateModel : null
                                            }
                                        }

                                        delegate: ItemDelegate {
                                            id: presetDelegate

                                            required property int index
                                            required property string modelData

                                            width: eqPresetCombo.width - 4
                                            height: 22
                                            hoverEnabled: true
                                            contentItem: Text {
                                                text: presetDelegate.modelData
                                                font.pixelSize: 11
                                                color: presetDelegate.hovered ? ThemeResolver.accent : ThemeResolver.white
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                color: presetDelegate.hovered ? ThemeResolver.menuHoverBackground : "transparent"
                                            }
                                        }

                                        onActivated: function(idx) {
                                            controlWindow.eqEnabled = true
                                            controlWindow.applyPreset(idx)
                                        }
                                    }

                                    FlatButton {
                                        text: KI18n.i18nc("@action:button", "Preset")
                                        implicitHeight: 22
                                        onClicked: {
                                            eqPresetCombo.currentIndex = 0
                                            controlWindow.applyPreset(0)
                                        }
                                    }
                                }

                                // 10-band EQ vertical sliders
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    spacing: 2

                                    Repeater {
                                        model: controlWindow.eqLabels

                                        delegate: ColumnLayout {
                                            id: bandCol

                                            required property int index
                                            required property string modelData

                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            spacing: 4

                                            Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: bandCol.modelData
                                                font.pixelSize: 9
                                                color: ThemeResolver.muted
                                            }

                                            VerticalControlSlider {
                                                Layout.alignment: Qt.AlignHCenter
                                                Layout.fillHeight: true
                                                from: -12
                                                to: 12
                                                stepSize: 1
                                                resetValue: 0
                                                value: controlWindow.eqGains[bandCol.index]
                                                enabled: controlWindow.eqEnabled
                                                onUserAdjusted: function(v) {
                                                    controlWindow.setEqBand(bandCol.index, v)
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Right VOL box (MST + WAV)
                            Rectangle {
                                Layout.preferredWidth: 74
                                Layout.fillHeight: true
                                color: "#2A2A2A"
                                radius: 2
                                border.width: 1
                                border.color: "#222222"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    spacing: 6

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: "VOL"
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: ThemeResolver.white
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        spacing: 4

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            spacing: 4

                                            Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: "MST"
                                                font.pixelSize: 9
                                                color: ThemeResolver.muted
                                            }

                                            VerticalControlSlider {
                                                Layout.alignment: Qt.AlignHCenter
                                                Layout.fillHeight: true
                                                from: 0
                                                to: Math.max(100, root.m_mpv.volumeMax)
                                                stepSize: AudioSettings.volumeStep
                                                resetValue: 100
                                                value: root.m_mpv.volume
                                                onUserAdjusted: function(v) {
                                                    const rounded = Math.round(v)
                                                    if (rounded !== root.m_mpv.volume) {
                                                        root.m_mpv.volume = rounded
                                                    }
                                                }
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            spacing: 4

                                            Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: "WAV"
                                                font.pixelSize: 9
                                                color: ThemeResolver.muted
                                            }

                                            VerticalControlSlider {
                                                Layout.alignment: Qt.AlignHCenter
                                                Layout.fillHeight: true
                                                from: 0
                                                to: 200
                                                stepSize: 5
                                                resetValue: 100
                                                value: controlWindow.wavVolume
                                                onUserAdjusted: function(v) {
                                                    controlWindow.wavVolume = Math.round(v)
                                                    controlWindow.applyAudioFilters()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // TAB 1: VIDEO
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                rowSpacing: 6
                                columnSpacing: 8

                                Text { text: KI18n.i18nc("@label", "Brightness"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -100; to: 100; stepSize: 1; resetValue: 0
                                    value: controlWindow.vidBrightness
                                    onUserAdjusted: function(v) {
                                        controlWindow.vidBrightness = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.Brightness, controlWindow.vidBrightness)
                                    }
                                }
                                Text { Layout.preferredWidth: 32; horizontalAlignment: Text.AlignRight; text: controlWindow.vidBrightness; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Contrast"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -100; to: 100; stepSize: 1; resetValue: 0
                                    value: controlWindow.vidContrast
                                    onUserAdjusted: function(v) {
                                        controlWindow.vidContrast = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.Contrast, controlWindow.vidContrast)
                                    }
                                }
                                Text { Layout.preferredWidth: 32; horizontalAlignment: Text.AlignRight; text: controlWindow.vidContrast; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Saturation"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -100; to: 100; stepSize: 1; resetValue: 0
                                    value: controlWindow.vidSaturation
                                    onUserAdjusted: function(v) {
                                        controlWindow.vidSaturation = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.Saturation, controlWindow.vidSaturation)
                                    }
                                }
                                Text { Layout.preferredWidth: 32; horizontalAlignment: Text.AlignRight; text: controlWindow.vidSaturation; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Gamma"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -100; to: 100; stepSize: 1; resetValue: 0
                                    value: controlWindow.vidGamma
                                    onUserAdjusted: function(v) {
                                        controlWindow.vidGamma = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.Gamma, controlWindow.vidGamma)
                                    }
                                }
                                Text { Layout.preferredWidth: 32; horizontalAlignment: Text.AlignRight; text: controlWindow.vidGamma; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Hue"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -100; to: 100; stepSize: 1; resetValue: 0
                                    value: controlWindow.vidHue
                                    onUserAdjusted: function(v) {
                                        controlWindow.vidHue = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.Hue, controlWindow.vidHue)
                                    }
                                }
                                Text { Layout.preferredWidth: 32; horizontalAlignment: Text.AlignRight; text: controlWindow.vidHue; color: ThemeResolver.muted; font.pixelSize: 11 }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                FlatCheckBox {
                                    text: KI18n.i18nc("@option:check", "Deinterlace")
                                    checked: controlWindow.vidDeinterlace
                                    onToggled: {
                                        controlWindow.vidDeinterlace = checked
                                        root.m_mpv.setProperty(MpvProperties.Deinterlace, checked)
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                FlatButton {
                                    text: "Zoom -"
                                    onClicked: FlownexPlayerApp.actions.zoomOutAction.trigger()
                                }
                                FlatButton {
                                    text: "Zoom +"
                                    onClicked: FlownexPlayerApp.actions.zoomInAction.trigger()
                                }
                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Rotate")
                                    onClicked: FlownexPlayerApp.actions.rotateClockwiseAction.trigger()
                                }
                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Reset")
                                    onClicked: {
                                        controlWindow.vidBrightness = 0
                                        controlWindow.vidContrast = 0
                                        controlWindow.vidSaturation = 0
                                        controlWindow.vidGamma = 0
                                        controlWindow.vidHue = 0
                                        controlWindow.vidDeinterlace = false
                                        root.m_mpv.setProperty(MpvProperties.Brightness, 0)
                                        root.m_mpv.setProperty(MpvProperties.Contrast, 0)
                                        root.m_mpv.setProperty(MpvProperties.Saturation, 0)
                                        root.m_mpv.setProperty(MpvProperties.Gamma, 0)
                                        root.m_mpv.setProperty(MpvProperties.Hue, 0)
                                        root.m_mpv.setProperty(MpvProperties.Deinterlace, false)
                                        root.m_mpv.setProperty(MpvProperties.VideoRotate, 0)
                                        FlownexPlayerApp.actions.zoomResetAction.trigger()
                                    }
                                }
                            }
                        }
                    }

                    // TAB 2: SUBTITLE
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                FlatCheckBox {
                                    text: KI18n.i18nc("@option:check", "Show Subtitles")
                                    checked: controlWindow.subVisible
                                    onToggled: {
                                        controlWindow.subVisible = checked
                                        root.m_mpv.setProperty(MpvProperties.SubtitleVisibility, checked)
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Prev")
                                    onClicked: FlownexPlayerApp.actions.subtitleCycleDownAction.trigger()
                                }
                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Next")
                                    onClicked: FlownexPlayerApp.actions.subtitleCycleUpAction.trigger()
                                }
                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Add...")
                                    enabled: root.m_mpv.currentUrl.toString() !== ""
                                    onClicked: FlownexPlayerApp.actions.addExternalSubtitleAction.trigger()
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                rowSpacing: 10
                                columnSpacing: 8

                                Text { text: KI18n.i18nc("@label", "Sync (s)"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: -10.0; to: 10.0; stepSize: 0.1; resetValue: 0.0
                                    value: controlWindow.subDelay
                                    onUserAdjusted: function(v) {
                                        controlWindow.subDelay = Math.round(v * 10) / 10
                                        root.m_mpv.setProperty(MpvProperties.SubtitleDelay, controlWindow.subDelay)
                                    }
                                }
                                Text { Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight; text: `${controlWindow.subDelay.toFixed(1)}s`; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Position"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: 0; to: 100; stepSize: 1; resetValue: 100
                                    value: controlWindow.subPos
                                    onUserAdjusted: function(v) {
                                        controlWindow.subPos = Math.round(v)
                                        root.m_mpv.setProperty(MpvProperties.SubtitlePosition, controlWindow.subPos)
                                    }
                                }
                                Text { Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight; text: `${controlWindow.subPos}%`; color: ThemeResolver.muted; font.pixelSize: 11 }

                                Text { text: KI18n.i18nc("@label", "Scale"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: 0.2; to: 3.0; stepSize: 0.05; resetValue: 1.0
                                    value: controlWindow.subScale
                                    onUserAdjusted: function(v) {
                                        controlWindow.subScale = Math.round(v * 100) / 100
                                        root.m_mpv.setProperty(MpvProperties.SubtitleScale, controlWindow.subScale)
                                    }
                                }
                                Text { Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight; text: `${controlWindow.subScale.toFixed(2)}x`; color: ThemeResolver.muted; font.pixelSize: 11 }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                FlatButton {
                                    text: "-0.5s"
                                    onClicked: {
                                        controlWindow.subDelay = Math.round((controlWindow.subDelay - 0.5) * 10) / 10
                                        root.m_mpv.setProperty(MpvProperties.SubtitleDelay, controlWindow.subDelay)
                                    }
                                }
                                FlatButton {
                                    text: "+0.5s"
                                    onClicked: {
                                        controlWindow.subDelay = Math.round((controlWindow.subDelay + 0.5) * 10) / 10
                                        root.m_mpv.setProperty(MpvProperties.SubtitleDelay, controlWindow.subDelay)
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                FlatButton {
                                    text: KI18n.i18nc("@action:button", "Reset")
                                    onClicked: {
                                        controlWindow.subDelay = 0.0
                                        controlWindow.subPos = 100
                                        controlWindow.subScale = 1.0
                                        root.m_mpv.setProperty(MpvProperties.SubtitleDelay, 0.0)
                                        root.m_mpv.setProperty(MpvProperties.SubtitlePosition, 100)
                                        root.m_mpv.setProperty(MpvProperties.SubtitleScale, 1.0)
                                    }
                                }
                            }
                        }
                    }

                    // TAB 3: PLAYBACK
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text { text: KI18n.i18nc("@label", "Speed"); color: ThemeResolver.textSecondary; font.pixelSize: 11 }
                                PanelHorizontalSlider {
                                    Layout.fillWidth: true
                                    from: 0.25; to: 4.0; stepSize: 0.05; resetValue: 1.0
                                    value: controlWindow.playSpeed
                                    onUserAdjusted: function(v) {
                                        const spd = Math.round(v * 100) / 100
                                        controlWindow.playSpeed = spd
                                        root.m_mpv.setPlaybackSpeed(spd)
                                    }
                                }
                                Text { Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight; text: `${controlWindow.playSpeed.toFixed(2)}x`; color: ThemeResolver.muted; font.pixelSize: 11 }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: [0.5, 1.0, 1.25, 1.5, 2.0]
                                    delegate: FlatButton {
                                        required property real modelData
                                        text: `${modelData}x`
                                        Layout.fillWidth: true
                                        onClicked: {
                                            controlWindow.playSpeed = modelData
                                            root.m_mpv.setPlaybackSpeed(modelData)
                                        }
                                    }
                                }
                            }

                            // A-B Loop section
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 54
                                color: "#2A2A2A"
                                radius: 2
                                border.width: 1
                                border.color: "#222222"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 6

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            text: KI18n.i18nc("@label", "A-B Repeat")
                                            color: ThemeResolver.white
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                        Text {
                                            text: `A: ${controlWindow.loopAText}   B: ${controlWindow.loopBText}`
                                            color: ThemeResolver.muted
                                            font.pixelSize: 10
                                        }
                                    }

                                    FlatButton {
                                        text: "Set A"
                                        onClicked: {
                                            root.m_mpv.setProperty(MpvProperties.ABLoopA, root.m_mpv.position)
                                            controlWindow.syncAllFromMpv()
                                        }
                                    }
                                    FlatButton {
                                        text: "Set B"
                                        onClicked: {
                                            root.m_mpv.setProperty(MpvProperties.ABLoopB, root.m_mpv.position)
                                            controlWindow.syncAllFromMpv()
                                        }
                                    }
                                    FlatButton {
                                        text: "Clear"
                                        onClicked: {
                                            root.m_mpv.setProperty(MpvProperties.ABLoopA, "no")
                                            root.m_mpv.setProperty(MpvProperties.ABLoopB, "no")
                                            controlWindow.syncAllFromMpv()
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                FlatCheckBox {
                                    text: KI18n.i18nc("@option:check", "Loop")
                                    checked: controlWindow.loopFileEnabled
                                    onToggled: {
                                        controlWindow.loopFileEnabled = checked
                                        root.m_mpv.setProperty(MpvProperties.LoopFile, checked ? "inf" : "no")
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                FlatButton { text: "-30s"; onClicked: FlownexPlayerApp.actions.seekBackwardBigAction.trigger() }
                                FlatButton { text: "-5s"; onClicked: FlownexPlayerApp.actions.seekBackwardSmallAction.trigger() }
                                FlatButton { text: "<|"; onClicked: FlownexPlayerApp.actions.frameStepBackwardAction.trigger() }
                                FlatButton { text: "|>"; onClicked: FlownexPlayerApp.actions.frameStepForwardAction.trigger() }
                                FlatButton { text: "+5s"; onClicked: FlownexPlayerApp.actions.seekForwardSmallAction.trigger() }
                                FlatButton { text: "+30s"; onClicked: FlownexPlayerApp.actions.seekForwardBigAction.trigger() }
                            }
                        }
                    }
                }
            }
        }
    }
}
