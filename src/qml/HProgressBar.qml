/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.flownexplayer
import org.kde.flownexplayer.utilities
import org.kde.flownexplayer.settings

RowLayout {
    id: root

    required property MpvVideo m_mpv

    property alias loopIndicator: loopIndicator
    property alias chaptersPopupIsOpen: chaptersPopup.visible
    property bool showChapterMarkers: GeneralSettings.showChapterMarkers
                                      && m_mpv.chaptersModel.rowCount * 20 < width

    function openChapterPopup(triggerItem: Item) {
        const x = (chaptersPopup.width + triggerItem.width) * -0.5
        const globalPoint = root.mapToGlobal(x, 0)
        const localPoint = root.mapFromGlobal(Kirigami.Units.largeSpacing, 0)
        chaptersPopup.x = globalPoint.x < 0 ? localPoint.x : x
        chaptersPopup.open()
    }

    spacing: 0

    Slider {
        id: slider

        property bool seekStarted: false
        property bool prePressPause: root.m_mpv.pause
        property double mouseX: 0

        function updateTooltip() : string {
            if (progressBarBackground.width === 0) {
                return
            }

            slider.mouseX = progressBarMouseArea.mouseX
            const time = progressBarMouseArea.mouseX / progressBarBackground.width * slider.to
            previewMpvLoader.position = time
            const chapterTitle = root.m_mpv.chaptersModel.titleAtPosition(time)
            const formattedTime = MiscUtils.formatTime(time)
            timePositionLabel.text = chapterTitle === ""
                    ? formattedTime
                    :`${formattedTime} - ${chapterTitle}`
        }

        from: 0
        to: root.m_mpv.duration
        implicitWidth: root.width
        implicitHeight: 16
        leftPadding: 0
        rightPadding: 0

        Layout.fillWidth: true
        Layout.preferredHeight: 16
        Layout.alignment: Qt.AlignVCenter

        handle: Item { visible: false }

        background: Item {
            id: progressBarBackground

            scale: slider.mirrored ? -1 : 1

            // Flownex Player 1px track, 2px accent fill and 6x6 white indicator
            Rectangle {
                x: 0
                y: (progressBarBackground.height - height) / 2
                width: progressBarBackground.width
                height: 1
                color: ThemeResolver.black600
            }

            Rectangle {
                x: 0
                y: (progressBarBackground.height - height) / 2
                width: Math.max(0, Math.min(1, slider.position)) * progressBarBackground.width
                height: 2
                color: ThemeResolver.accent
            }

            Rectangle {
                id: loopIndicator

                property double startPosition: -1
                property double endPosition: -1

                x: startPosition / root.m_mpv.duration * progressBarBackground.width
                y: (progressBarBackground.height - height) / 2
                width: endPosition === -1
                       ? 1
                       : Math.max(1, (endPosition / root.m_mpv.duration * progressBarBackground.width) - x)
                height: 2
                color: Qt.rgba(0, 0, 0, 0.55)
                visible: startPosition !== -1
                z: 110
            }

            Repeater {
                model: root.m_mpv.seekableRangesModel
                delegate: Rectangle {
                    required property double start
                    required property double end

                    objectName: "seekableRangeDelegate"

                    x: start / root.m_mpv.duration * progressBarBackground.width
                    y: (progressBarBackground.height - height) / 2
                    z: 200
                    width: end / root.m_mpv.duration * progressBarBackground.width - x
                    height: 2
                    color: Qt.darker(ThemeResolver.accent, 1.35)
                }
            }

            Rectangle {
                x: Math.max(0, Math.min(1, slider.position)) * (progressBarBackground.width - width)
                y: (progressBarBackground.height - height) / 2
                z: 300
                width: 6
                height: 6
                radius: width / 2
                color: ThemeResolver.white
            }

            // Flownex Player style seek preview card
            Rectangle {
                id: previewCard

                readonly property bool active: progressBarMouseArea.containsMouse && root.m_mpv.duration > 0
                readonly property real pointerX: slider.pressed
                                                 ? (slider.value / slider.to) * progressBarBackground.width
                                                 : slider.mouseX

                x: Math.max(0, Math.min(progressBarBackground.width - width, pointerX - width / 2))
                y: -height - 10
                z: 400
                width: 200
                height: previewColumn.implicitHeight + 4
                visible: active
                color: ThemeResolver.gray900
                radius: 0
                border.width: 1
                border.color: ThemeResolver.accent

                Rectangle {
                    z: -1
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: 0
                    color: Qt.rgba(0, 0, 0, 0.45)
                }

                Column {
                    id: previewColumn

                    anchors.fill: parent
                    anchors.margins: 2
                    spacing: 0

                    Rectangle {
                        width: parent.width
                        height: 112
                        color: ThemeResolver.black
                        radius: 0
                        clip: true

                        Loader {
                            id: previewMpvLoader

                            property string file: root.m_mpv.currentUrl
                            property double position: 0
                            property double aspectRatio: 2

                            anchors.fill: parent
                            active: GeneralSettings.showPreviewThumbnail
                                    && previewMpvLoader.file !== ""
                                    && root.m_mpv.playbackState !== MpvItem.PlaybackState.Stopped
                                    && root.m_mpv.isLocalFile
                                    && root.m_mpv.isVideo
                            visible: active
                            asynchronous: true
                            sourceComponent: MpvPreview {
                                id: mpvPreview
                                accuratePreview: GeneralSettings.accuratePreviewThumbnail
                                position: previewMpvLoader.position
                                file: previewMpvLoader.file

                                onAspectRatioChanged: previewMpvLoader.aspectRatio = aspectRatio || 2
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: timePositionLabel.implicitHeight + 12
                        color: ThemeResolver.gray900
                        radius: 6

                        Text {
                            id: timePositionLabel

                            anchors.centerIn: parent
                            elide: Text.ElideRight
                            color: ThemeResolver.white
                            font.pixelSize: 12
                            font.bold: true
                            maximumLineCount: 1
                        }
                    }
                }
            }

            MouseArea {
                id: progressBarMouseArea

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.MiddleButton | Qt.RightButton

                onClicked: function(mouse) {
                    if (mouse.button === Qt.MiddleButton) {
                        if (!GeneralSettings.showChapterMarkers) {
                            return
                        }

                        const time = mouseX / progressBarBackground.width * slider.to
                        const chapters = root.m_mpv.getProperty(MpvProperties.ChapterList)
                        const nextChapter = chapters.findIndex(chapter => chapter.time > time)
                        root.m_mpv.chapter = nextChapter
                    }
                    if (mouse.button === Qt.RightButton && root.m_mpv.chaptersModel.rowCount > 0) {
                        chaptersPopup.x = mouseX - chaptersPopup.width * 0.5
                        chaptersPopup.open()
                    }
                }

                onMouseXChanged: {
                    slider.updateTooltip()
                }

                onWheel: function(wheel) {
                    if (wheel.angleDelta.y > 0) {
                        FlownexPlayerApp.actions.seekForwardMediumAction.trigger()
                    } else if (wheel.angleDelta.y) {
                        FlownexPlayerApp.actions.seekBackwardMediumAction.trigger()
                    }
                }
            }
        }

        onToChanged: {
            value = root.m_mpv.position
            slider.updateTooltip()
        }

        onMoved: {
            if (!pressed) {
                return
            }

            root.m_mpv.commandAsync(["seek", slider.value, "absolute"])
            const chapterTitle = root.m_mpv.chaptersModel.titleAtPosition(slider.value)
            const formattedTime = MiscUtils.formatTime(slider.value)
            timePositionLabel.text = chapterTitle === ""
                    ? formattedTime
                    :`${formattedTime} - ${chapterTitle}`

            const previewItem = previewMpvLoader.item as MpvPreview
            if (previewItem === null || !root.m_mpv.isLocalFile) {
                return
            }
            previewItem.commandAsync(["seek", slider.value, "absolute"])
        }

        onPressedChanged: {
            if (pressed) {
                slider.prePressPause = root.m_mpv.getProperty(MpvProperties.Pause)
                root.m_mpv.setPropertyBlocking(MpvProperties.Pause, true)
            } else {
                root.m_mpv.setPropertyBlocking(MpvProperties.Pause, slider.prePressPause)
            }
        }

        // create markers for the chapters
        Repeater {
            id: chaptersInstantiator

            model: root.showChapterMarkers
                   ? root.m_mpv.chaptersModel
                   : 0
            delegate: Rectangle {
                required property double startTime

                x: slider.mirrored
                   ? progressBarBackground.width - (startTime / root.m_mpv.duration * progressBarBackground.width)
                   : startTime / root.m_mpv.duration * progressBarBackground.width
                y: (slider.height - height) / 2
                height: 6
                width: 2
                color: ThemeResolver.white
                opacity: 0.85
            }
        }

        Popup {
            id: chaptersPopup

            property int itemHeight
            property int itemBiggestWidth: 1
            property int maxWidth: Math.max(Kirigami.Units.gridUnit * 40, root.width * 0.8)

            y: -height - slider.height
            z: 20
            width: Math.min(itemBiggestWidth, maxWidth)
            height: Math.min(root.m_mpv.height, listViewContainer.contentHeight)
            modal: true
            padding: 0

            background: Rectangle {
                color: ThemeResolver.gray900
                radius: 4
                border.width: 1
                border.color: ThemeResolver.black600
            }

            onOpened: {
                listView.positionViewAtIndex(root.m_mpv.chapter, ListView.Beginning)
            }

            ScrollView {
                id: listViewContainer

                anchors.fill: parent

                ListView {
                    id: listView

                    clip: true
                    footerPositioning: ListView.OverlayFooter
                    model: root.m_mpv.chaptersModel
                    reuseItems: true
                    delegate: RadioDelegate {
                        id: menuitem

                        required property int index
                        required property string title
                        required property double startTime

                        text: `${MiscUtils.formatTime(menuitem.startTime)} - ${menuitem.title}`
                        checked: menuitem.index === root.m_mpv.chapter
                        width: ListView.view.width
                        onClicked: {
                            chaptersPopup.close()
                            root.m_mpv.chapter = menuitem.index
                        }
                        onImplicitWidthChanged: {
                            let popup = chaptersPopup
                            popup.itemBiggestWidth = Math.max(implicitWidth + 50, popup.width)
                            popup.itemHeight = height
                        }
                    }
                    footer: ToolBar {
                        z: 100
                        width: parent.width
                        height: 26
                        CheckBox {
                            id: skipChaptersCheckBox

                            anchors.verticalCenter: parent.verticalCenter
                            text: KI18n.i18nc("@action:inmenu", "Skip Chapters")
                            checked: PlaybackSettings.skipChapters
                            onCheckedChanged: {
                                PlaybackSettings.skipChapters = checked
                                PlaybackSettings.save()
                            }

                            ToolTip {
                                text: KI18n.i18nc("@info:tooltip", "Automatically skips chapters containing certain words/characters.\nCheck “Playback” settings for more details.")
                                delay: FlownexPlayerApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                                visible: skipChaptersCheckBox.hovered
                                         && (GeneralSettings.showExplanatoryToolTips || FlownexPlayerApp.isAltKeyPressed)
                            }
                        }
                    }
                }
            }
        }

        Connections {
            target: root.m_mpv
            function onFileStarted() {
                loopIndicator.startPosition = -1
                loopIndicator.endPosition = -1
                previewMpvLoader.file = root.m_mpv.currentUrl
            }
            function onPositionChanged() {
                if (!slider.seekStarted) {
                    slider.value = root.m_mpv.position
                }
            }
        }
    }
}
