/*
 * SPDX-FileCopyrightText: 2024 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.ki18n

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer
import org.kde.flownexplayer.playlist
import org.kde.flownexplayer.settings

Item {
    id: root

    required property MpvVideo m_mpv
    required property PlaylistsManager playlistsManager
    required property MenuBarLoader m_menuBarLoader
    required property Header m_header

    property alias progressBar: progressBar
    property string footerState: isFloating ? "hidden" : "visible"
    property bool isFloating: !GeneralSettings.compactFlatTheme && GeneralSettings.footerStyle === "floating"
    property bool isSmallSize: width < 600
    property int buttonSize: ThemeResolver.iconSize
    property int floatingMargin: 6
    property bool playlistOpen: false

    implicitWidth: Window.window ? Window.window.contentItem.width : 600
    implicitHeight: root.isFloating
                    ? footer.height + root.floatingMargin * 2
                    : footer.height

    component ControlButton: Item {
        id: controlButton

        property url iconSource
        property int iconWidth: 10
        property int iconHeight: 10
        property string tooltipText: ""

        signal clicked()

        implicitWidth: iconWidth + 32
        implicitHeight: 30

        Rectangle {
            anchors.fill: parent
            radius: 0
            color: controlMouseArea.pressed && controlButton.enabled
                   ? ThemeResolver.surfacePressed
                   : (controlMouseArea.containsMouse && controlButton.enabled
                      ? ThemeResolver.surfaceHover
                      : "transparent")
        }

        FlownexIcon {
            anchors.centerIn: parent
            width: controlButton.iconWidth
            height: controlButton.iconHeight
            source: controlButton.iconSource
            color: ThemeResolver.white
            opacity: controlButton.enabled ? 1.0 : 0.35
        }

        MouseArea {
            id: controlMouseArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: controlButton.clicked()
        }

        ToolTip.text: controlButton.tooltipText
        ToolTip.delay: FlownexPlayerApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
        ToolTip.visible: controlMouseArea.containsMouse
                         && controlButton.tooltipText.length > 0
                         && (GeneralSettings.showExplanatoryToolTips || FlownexPlayerApp.isAltKeyPressed)
    }

    ToolBar {
        id: footer

        x: root.isFloating ? root.floatingMargin : 0
        width: root.isFloating
               ? Math.max(0, root.width - root.floatingMargin * 2)
               : root.width
        height: ThemeResolver.footerHeight
        implicitHeight: ThemeResolver.footerHeight
        state: root.footerState
        padding: 0
        spacing: 0
        position: ToolBar.Footer
        hoverEnabled: true
        background: Rectangle {
            color: GeneralSettings.compactFlatTheme ? ThemeResolver.black : ThemeResolver.gray900
            radius: root.isFloating ? 6 : 0
        }

        Connections {
            target: FlownexPlayerApp
            function onQmlApplicationMouseLeave() {
                if (root.isFloating) {
                    hideFooterTimer.start()
                }
            }
        }

        Connections {
            target: root.m_mpv
            function onMousePositionChanged(x, y) {
                Qt.callLater(footer.setState)
            }
        }

        Timer {
            interval: 50
            running: !root.isFloating
            repeat: true
            onTriggered: {
                Qt.callLater(footer.staticState)
            }
        }

        Timer {
            id: hideFooterTimer

            running: false
            repeat: false
            interval: 1000
            onTriggered: {
                if (footer.hovered || progressBar.chaptersPopupIsOpen) {
                    return
                }

                root.footerState = "hidden"
            }
        }

        Column {
            anchors.fill: parent
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            anchors.bottomMargin: 2
            anchors.topMargin: 1
            spacing: 1

            // Progress bar + volume row
            Rectangle {
                width: parent.width
                height: 16
                color: ThemeResolver.gray900

                HProgressBar {
                    id: progressBar

                    anchors.left: parent.left
                    anchors.right: volumeGroup.left
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    height: 16
                    m_mpv: root.m_mpv
                }

                Row {
                    id: volumeGroup

                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Item {
                        width: 11
                        height: 9
                        anchors.verticalCenter: parent.verticalCenter

                        FlownexIcon {
                            anchors.fill: parent
                            source: root.m_mpv.mute || root.m_mpv.volume === 0
                                    ? "qrc:/flownex-icons/volume_mute.svg"
                                    : "qrc:/flownex-icons/volume.svg"
                            color: ThemeResolver.white
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: FlownexPlayerApp.actions.muteAction.trigger()
                        }
                    }

                    VolumeSlider {
                        id: volumeSlider

                        width: 63
                        height: 16
                        m_mpv: root.m_mpv
                    }
                }
            }

            // Action row
            Rectangle {
                width: parent.width
                height: 30
                color: ThemeResolver.gray900

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    ControlButton {
                        id: playPauseButton

                        iconSource: root.m_mpv.pause || root.m_mpv.playbackState === MpvItem.PlaybackState.Stopped
                                    ? "qrc:/flownex-icons/play.svg"
                                    : "qrc:/flownex-icons/pause.svg"
                        iconWidth: 8
                        iconHeight: 10
                        tooltipText: root.m_mpv.pause
                                     ? KI18n.i18nc("@info:tooltip", "Start playback")
                                     : KI18n.i18nc("@info:tooltip", "Pause playback")
                        onClicked: FlownexPlayerApp.actions.playPauseAction.trigger()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: ThemeResolver.black
                    }

                    ControlButton {
                        iconSource: "qrc:/flownex-icons/stop_video.svg"
                        iconWidth: 10
                        iconHeight: 10
                        tooltipText: KI18n.i18nc("@info:tooltip", "Stop")
                        onClicked: FlownexPlayerApp.actions.stopAction.trigger()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: ThemeResolver.black
                    }

                    ControlButton {
                        id: previousButton

                        iconSource: "qrc:/flownex-icons/previous.svg"
                        iconWidth: 7
                        iconHeight: 10
                        enabled: root.playlistsManager.activePlaylist ? root.playlistsManager.activePlaylist.itemCount > 1 : false
                        tooltipText: KI18n.i18nc("@info:tooltip", "Play previous file")
                        onClicked: FlownexPlayerApp.actions.playPreviousAction.trigger()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: ThemeResolver.black
                    }

                    ControlButton {
                        id: nextButton

                        iconSource: "qrc:/flownex-icons/next.svg"
                        iconWidth: 8
                        iconHeight: 10
                        enabled: root.playlistsManager.activePlaylist ? root.playlistsManager.activePlaylist.itemCount > 1 : false
                        tooltipText: KI18n.i18nc("@info:tooltip", "Play next file")
                        onClicked: FlownexPlayerApp.actions.playNextAction.trigger()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: ThemeResolver.black
                    }

                    ControlButton {
                        iconSource: "qrc:/flownex-icons/open_video.svg"
                        iconWidth: 11
                        iconHeight: 10
                        tooltipText: KI18n.i18nc("@info:tooltip", "Open file")
                        onClicked: FlownexPlayerApp.actions.openFileAction.trigger()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: ThemeResolver.black
                    }

                    // Time counter
                    Item {
                        Layout.preferredWidth: timeRow.implicitWidth + 20
                        Layout.fillHeight: true

                        Row {
                            id: timeRow

                            anchors.centerIn: parent
                            spacing: 0

                            Text {
                                text: root.m_mpv.formattedPosition
                                color: ThemeResolver.white
                                opacity: 0.7
                                font.pixelSize: 14
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Item {
                                width: slashText.implicitWidth + 14
                                height: slashText.implicitHeight
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    id: slashText

                                    anchors.centerIn: parent
                                    text: "/"
                                    color: ThemeResolver.black500
                                    font.pixelSize: 12
                                }
                            }

                            Text {
                                text: root.m_mpv.formattedDuration
                                color: ThemeResolver.white
                                opacity: 0.7
                                font.pixelSize: 14
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        HoverHandler { id: timeHover }

                        ToolTip.text: KI18n.i18nc("@info:tooltip", "Remaining: %1", root.m_mpv.formattedRemaining)
                        ToolTip.visible: timeHover.hovered && GeneralSettings.showExplanatoryToolTips
                        ToolTip.delay: FlownexPlayerApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                    }

                    // Keep the chapters popup accessible when markers are hidden.
                    ControlButton {
                        id: chaptersMenuButton

                        visible: !progressBar.showChapterMarkers && root.m_mpv.chaptersModel.rowCount > 0
                        iconSource: "qrc:/flownex-icons/chevron_down.svg"
                        iconWidth: 9
                        iconHeight: 5
                        implicitWidth: 26
                        tooltipText: KI18n.i18nc("@info:tooltip", "Open chapters menu")
                        onClicked: progressBar.openChapterPopup(chaptersMenuButton)
                    }

                    Item { Layout.fillWidth: true }

                    HamburgerMenu {
                        id: hamburgerMenu

                        Layout.preferredHeight: 30
                        m_mpv: root.m_mpv
                        m_menuBarLoader: root.m_menuBarLoader

                        position: HamburgerMenu.Position.Footer
                        visible: root.m_menuBarLoader.state === "hidden" && !root.m_header.visible
                    }

                    // Settings / Control Panel gear button (matches PotPlayer yellow gear)
                    Item {
                        id: settingsButton

                        Layout.preferredWidth: 32
                        Layout.fillHeight: true

                        Rectangle {
                            anchors.fill: parent
                            radius: 0
                            color: settingsMouseArea.pressed
                                   ? ThemeResolver.surfacePressed
                                   : (settingsMouseArea.containsMouse ? ThemeResolver.surfaceHover : "transparent")
                        }

                        FlownexIcon {
                            anchors.centerIn: parent
                            width: 13
                            height: 13
                            source: "qrc:/flownex-icons/settings_gear.svg"
                            color: ThemeResolver.accent
                        }

                        MouseArea {
                            id: settingsMouseArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: FlownexPlayerApp.actions.toggleControlPanelAction.trigger()
                        }

                        ToolTip.text: KI18n.i18nc("@info:tooltip", "Control Panel")
                        ToolTip.delay: FlownexPlayerApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                        ToolTip.visible: settingsMouseArea.containsMouse
                                         && (GeneralSettings.showExplanatoryToolTips || FlownexPlayerApp.isAltKeyPressed)
                    }

                    // Toggle playlist button
                    Item {
                        id: playlistToggle

                        Layout.preferredWidth: 37
                        Layout.fillHeight: true

                        Rectangle {
                            x: 0
                            width: 1
                            height: parent.height
                            color: ThemeResolver.black
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 1
                            radius: 0
                            color: playlistMouseArea.pressed
                                   ? ThemeResolver.surfacePressed
                                   : (playlistMouseArea.containsMouse
                                      ? ThemeResolver.surfaceHover
                                      : "transparent")
                        }

                        FlownexIcon {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            source: "qrc:/flownex-icons/playlist_burger.svg"
                            color: root.playlistOpen ? ThemeResolver.accent : ThemeResolver.white
                        }

                        MouseArea {
                            id: playlistMouseArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: FlownexPlayerApp.actions.togglePlaylistAction.trigger()
                        }
                    }
                }
            }
        }

        function setState() : void {
            if (root.isFloating) {
                floatingState()
            } else {
                staticState()
            }
        }

        function floatingState() {
            if (GeneralSettings.floatingFooterTrigger === "EveryMouseMovement") {
                hideFooterTimer.stop()
                root.footerState = "visible"
                if (root.m_mpv.mouseY < root.m_mpv.height - footer.height * 2) {
                    hideFooterTimer.restart()
                }
            } else {
                if (root.m_mpv.mouseY > root.m_mpv.height - footer.height * 2) {
                    const mainWindow = root.Window.window as Main
                    if (mainWindow.containsMouse) {
                        hideFooterTimer.stop()
                        root.footerState = "visible"
                    }
                } else {
                    hideFooterTimer.start()
                }
            }
        }

        function staticState() {
            const mainWindow = Window.window as Main
            if (!mainWindow.isFullScreen()
                    || (root.m_mpv.mouseY > root.m_mpv.height - footer.height * 2 && mainWindow.containsMouse)) {
                root.footerState = "visible"
            } else {
                root.footerState = "hidden"
            }
        }

        states: [
            State {
                name: "hidden"
                PropertyChanges {
                    footer.y: root.height
                    footer.visible: false
                }
            },
            State {
                name : "visible"
                PropertyChanges {
                    footer.y: 0
                    footer.visible: true
                }
            }
        ]

        transitions: [
            Transition {
                from: "visible"
                to: "hidden"

                SequentialAnimation {
                    ParallelAnimation {
                        NumberAnimation {
                            target: footer
                            property: "y"
                            duration: Kirigami.Units.shortDuration
                            easing.type: Easing.Linear
                        }
                    }
                    PropertyAction {
                        target: footer
                        property: "visible"
                        value: false
                    }
                }
            },
            Transition {
                from: "hidden"
                to: "visible"

                SequentialAnimation {
                    PropertyAction {
                        target: footer
                        property: "visible"
                        value: true
                    }
                    ParallelAnimation {
                        NumberAnimation {
                            target: footer
                            property: "y"
                            duration: Kirigami.Units.shortDuration
                            easing.type: Easing.Linear
                        }
                    }
                }
            }
        ]
    }
}
