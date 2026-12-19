/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Qt5Compat.GraphicalEffects

import org.kde.ki18n

import org.kde.flownexplayer
import org.kde.flownexplayer.playlist
import org.kde.flownexplayer.utilities
import org.kde.flownexplayer.settings

import org.kde.kirigami as Kirigami

MpvItem {
    id: root

    property var window: Window.window
    property int preMinimizePlaybackState: MpvItem.PlaybackState.Playing
    property alias mouseY: mouseArea.mouseY
    property bool isRemoteUrl: typeof currentUrl.toString() === "string" && currentUrl.toString().startsWith("http")

    property real savedPlaybackSpeed: 1.0
    property bool speedBoostActive: false
    property string pendingClickAction: ""

    signal mousePositionChanged(double x, double y)
    signal openPlaylist()
    signal closePlaylist()
    signal filesDropped(list<url> urls, int mode)

    onPlayNext: { FlownexPlayerApp.actions.playNextAction.trigger() }
    onPlayPrevious: { FlownexPlayerApp.actions.playPreviousAction.trigger() }

    Timer {
        id: hideCursorTimer

        running: root.window.isFullScreen() && mouseArea.containsMouse

        repeat: true
        interval: 2000
        onTriggered: mouseArea.hideCursor = true
    }

    MouseArea {
        id: mouseArea

        property bool hideCursor: false

        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton | Qt.ForwardButton | Qt.BackButton
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: hideCursor && root.window.isFullScreen() ? Qt.BlankCursor : Qt.ArrowCursor

        onPositionChanged: {
            root.mousePositionChanged(mouseX, mouseY)

            hideCursor = false
            hideCursorTimer.restart()

            if (root.window.isFullScreen()) {
                if (PlaylistSettings.canToggleWithMouse) {
                    if (PlaylistSettings.position === "right") {
                        if (mouseX >= width - 20) {
                            root.openPlaylist()
                        }
                    } else if (mouseX <= 20) {
                        root.openPlaylist()
                    }
                }
                return
            }

            if (!PlaylistSettings.canToggleWithMouse || GeneralSettings.compactFlatTheme) {
                return
            }
            if (PlaylistSettings.position === "right") {
                if (mouseX > width - 50) {
                    root.openPlaylist()
                } else {
                    root.closePlaylist()
                }
            } else {
                if (mouseX < 50) {
                    root.openPlaylist()
                } else {
                    root.closePlaylist()
                }
            }
        }

        onContainsMouseChanged: {
            if (!containsMouse && pressed && root.speedBoostActive) {
                root.deactivateSpeedBoost()
            }
        }

        onWheel: function(wheel) {
            const model = Models.mouseActionsModel
            let actionName
            let modifier = wheel.modifiers
            if (wheel.angleDelta.y > 0) {
                actionName = model.getAction(MouseActionsModel.ScrollUp, modifier)
            } else if (wheel.angleDelta.y) {
                actionName = model.getAction(MouseActionsModel.ScrollDown, modifier)
            }

            if (actionName) {
                FlownexPlayerApp.actions[actionName].trigger()
            }
        }

        onPressed: function(mouse) {
            focus = true
            const model = Models.mouseActionsModel
            let actionName
            let modifier = mouse.modifiers
            if (mouse.button === Qt.LeftButton) {
                actionName = model.getAction(Qt.LeftButton, modifier)
            } else if (mouse.button === Qt.MiddleButton) {
                actionName = model.getAction(Qt.MiddleButton, modifier)
            } else if (mouse.button === Qt.RightButton) {
                actionName = model.getAction(Qt.RightButton, modifier)
            } else if (mouse.button === Qt.ForwardButton) {
                actionName = model.getAction(Qt.ForwardButton, modifier)
            } else if (mouse.button === Qt.BackButton) {
                actionName = model.getAction(Qt.BackButton, modifier)
            }

            // For left button, defer action trigger to distinguish click vs long press
            if (mouse.button === Qt.LeftButton && actionName) {
                root.pendingClickAction = actionName
                clickTimer.start()
                speedBoostTimer.start()
            } else if (actionName) {
                // Other buttons: trigger immediately
                FlownexPlayerApp.actions[actionName].trigger()
            }
        }

        onDoubleClicked: function(mouse) {
            focus = true
            const model = Models.mouseActionsModel
            let actionName
            let modifier = mouse.modifiers
            if (mouse.button === Qt.LeftButton) {
                actionName = model.getAction(Qt.LeftButton, modifier, true)
            } else if (mouse.button === Qt.MiddleButton) {
                actionName = model.getAction(Qt.MiddleButton, modifier, true)
            } else if (mouse.button === Qt.RightButton) {
                actionName = model.getAction(Qt.RightButton, modifier, true)
            } else if (mouse.button === Qt.ForwardButton) {
                actionName = model.getAction(Qt.ForwardButton, modifier, true)
            } else if (mouse.button === Qt.BackButton) {
                actionName = model.getAction(Qt.BackButton, modifier, true)
            }

            if (actionName) {
                FlownexPlayerApp.actions[actionName].trigger()
            }
        }

        onReleased: function(mouse) {
            if (mouse.button === Qt.LeftButton) {
                clickTimer.stop()
                speedBoostTimer.stop()

                if (root.pendingClickAction && !root.speedBoostActive) {
                    // Quick click - trigger the action
                    FlownexPlayerApp.actions[root.pendingClickAction].trigger()
                }
                root.pendingClickAction = ""

                if (root.speedBoostActive) {
                    deactivateSpeedBoost()
                }
            }
        }
    }

    Timer {
        id: speedBoostTimer
        interval: 300
        repeat: false
        onTriggered: {
            if (mouseArea.pressed && mouseArea.containsMouse) {
                activateSpeedBoost()
            }
        }
    }

    Timer {
        id: clickTimer
        interval: 200
        repeat: false
        onTriggered: {
            // Click timer fired - this is a long press, not a click
            // Clear pending action so it won't trigger on release
            root.pendingClickAction = ""
        }
    }

    function activateSpeedBoost() {
        if (root.playbackState !== MpvItem.PlaybackState.Playing) {
            return
        }
        root.savedPlaybackSpeed = root.playbackSpeed
        root.setPlaybackSpeed(PlaybackSettings.speedBoostMultiplier)
        root.speedBoostActive = true
    }

    function deactivateSpeedBoost() {
        if (root.speedBoostActive) {
            root.setPlaybackSpeed(root.savedPlaybackSpeed)
            root.speedBoostActive = false
        }
    }

    // Deactivate speed boost when playback stops/pauses
    onPlaybackStateChanged: {
        if (playbackState !== MpvItem.PlaybackState.Playing && speedBoostActive) {
            deactivateSpeedBoost()
        }
        switch(playbackState) {
        case MpvItem.PlaybackState.Stopped:
            loadingIndicator.play = false
            break
        case MpvItem.PlaybackState.Playing:
            loadingIndicator.play = false
            break
        case MpvItem.PlaybackState.Loading:
            if (root.isRemoteUrl) {
                loadingIndicator.play = true
            }
            break
        }
    }

    Rectangle {
        id: speedBoostBadge

        visible: root.speedBoostActive
        width: 72
        height: 36
        radius: Kirigami.Units.cornerRadius
        color: ThemeResolver.accent
        opacity: 0.9

        anchors {
            top: parent.top
            right: parent.right
            margins: Kirigami.Units.largeSpacing
        }

        Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
        }

        Label {
            anchors.centerIn: parent
            text: PlaybackSettings.speedBoostMultiplier.toFixed(1).replace(/\.0$/, "") + "x"
            font.bold: true
            font.pixelSize: 18
            color: ThemeResolver.black

            layer.enabled: true
            layer.effect: DropShadow {
                cached: true
                verticalOffset: 1
                horizontalOffset: 1
                color: ThemeResolver.black
                radius: 4
                spread: 0.3
                samples: 16
            }
        }
    }

    DropArea {
        id: dropArea

        property bool dragMedia: false
        property bool dragSubtitle: false
        property int subtitleIndex: -1
        property bool mouseOnTopPart: containsDrag && dragMedia && drag.y <= height * 0.25
        property bool mouseOnBottomPart: containsDrag && dragMedia && drag.y > height * 0.25

        anchors.fill: parent
        keys: ["text/uri-list"]

        onEntered: function (drag) {
            for (var i = 0; i < drag.urls.length; ++i) {
                let mimeType = MiscUtils.mimeType(drag.urls[i])
                let isDir = PathUtils.isDir(drag.urls[i])
                if (mimeType.startsWith("video/") || mimeType.startsWith("audio/") || isDir) {
                    dragMedia = true
                    return
                }
                if (root.window.acceptedSubtitleTypes.includes(mimeType)) {
                    dragSubtitle = true
                    subtitleIndex = i
                }
            }
        }

        onExited: {
            dragMedia = false
            dragSubtitle = false
            subtitleIndex = -1
        }

        onDropped: function (drop) {
            if (dragSubtitle && !dragMedia) {
                // If dragging multiple items and none of them is a media, and if there is a subtitle, load it
                root.addSubtitles(drop.urls[subtitleIndex])
                return
            }
            if (mouseOnTopPart) {
                // Append to playlist
                root.filesDropped(drop.urls, PlaylistModel.Append)
                return
            }
            if (mouseOnBottomPart) {
                // Clear the playlist
                let isDir = PathUtils.isDir(drop.urls[0])
                if (drop.urls.length > 1 || isDir) {
                    // More than one file/folder dragged. Or at least one folder dragged.
                    root.filesDropped(drop.urls, PlaylistModel.Clear)
                } else {
                    // One file dragged
                    root.window.openFile(drop.urls[0], RecentFilesModel.OpenedFrom.ExternalApp)
                }
            }
        }

        Rectangle {
            id: topDropRect

            visible: dropArea.containsDrag
            color: "transparent"
            width: parent.width
            height: parent.height * 0.25
            radius: Kirigami.Units.cornerRadius

            anchors {
                top: dropArea.top
                left: dropArea.left
                right: dropArea.right
                margins: Kirigami.Units.smallSpacing
            }

            border {
                color: dropArea.mouseOnTopPart
                       ? Kirigami.Theme.activeTextColor
                       : "transparent"
                width: dropArea.mouseOnTopPart ? 3 : 0
            }

            Label {
                anchors.fill: parent
                anchors.centerIn: parent

                text: KI18n.i18nc("@info:drag&drop append items", "Add to Playlist")
                elide: Text.ElideRight
                color: Kirigami.Theme.textColor
                opacity: dropArea.mouseOnTopPart ? 1 : 0.7

                font.pointSize: dropArea.calculateAdaptiveFontSize(12, 30, 400, 1200)
                font.bold: true
                horizontalAlignment: Qt.AlignCenter
                verticalAlignment: Qt.AlignVCenter
                layer.enabled: true
                layer.effect: DropShadow {
                    cached: true
                    verticalOffset: 1
                    horizontalOffset: 1
                    color: Kirigami.Theme.backgroundColor
                    radius: 12
                    spread: 0.4
                    samples: 20
                }
            }
        }

        Rectangle {
            id: bottomDropRect

            visible: dropArea.containsDrag
            width: parent.width
            color: "transparent"
            radius: 0

            anchors {
                top: topDropRect.bottom
                left: dropArea.left
                right: dropArea.right
                bottom: dropArea.bottom
                margins: Kirigami.Units.smallSpacing
            }

            border {
                color: dropArea.mouseOnBottomPart
                       ? ThemeResolver.accent
                       : "transparent"
                width: dropArea.mouseOnBottomPart ? 3 : 0
            }

            Label {
                anchors.fill: parent
                anchors.centerIn: parent

                text: KI18n.i18nc("@info:drag&drop play now", "Play Now")
                elide: Text.ElideRight
                color: Kirigami.Theme.textColor
                opacity: dropArea.mouseOnBottomPart ? 1 : 0.7

                font.pointSize: dropArea.calculateAdaptiveFontSize(18, 36, 400, 1200)
                font.bold: true
                horizontalAlignment: Qt.AlignCenter
                verticalAlignment: Qt.AlignVCenter
                layer.enabled: true
                layer.smooth: true
                layer.effect: DropShadow {
                    cached: true
                    verticalOffset: 1
                    horizontalOffset: 1
                    color: Kirigami.Theme.backgroundColor
                    radius: 12
                    spread: 0.4
                    samples: 20
                }
            }
        }

        function calculateAdaptiveFontSize(minPoint, maxPoint, maxWinHeight, maxWinWidth) {
            let width = root.window.width
            let height = root.window.height
            let cappedWidth = Math.min(Math.max(root.window.minimumWidth, width), maxWinWidth)
            let cappedHeight = Math.min(Math.max(root.window.minimumHeight, height), maxWinHeight)
            const widthScale = maxWinWidth - root.window.minimumWidth
            const heightScale = maxWinHeight - root.window.minimumHeight
            const pointScale = maxPoint - minPoint

            // calculate a font point size separately by considering both current width and height
            let wPoint = (((cappedWidth - root.window.minimumWidth) * pointScale) / widthScale) + minPoint
            let hPoint = (((cappedHeight - root.window.minimumHeight) * pointScale) / heightScale) + minPoint
            return Math.min(wPoint, hPoint)
        }
    }

    // Flownex Player no-media placeholder
    Item {
        id: flownexPlaceholder

        visible: root.playbackState === MpvItem.PlaybackState.Stopped
                 && root.currentUrl.toString() === ""
        anchors.centerIn: parent
        width: 72
        height: 72

        Image {
            anchors.fill: parent
            source: "qrc:/data/icons/256-apps-flownexplayer.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }
    }

    Rectangle {
        id: loadingIndicator

        property bool play: false
        property int size: 200

        visible: !flownexPlaceholder.visible
                 && (root.playbackState === MpvItem.PlaybackState.Stopped
                     || (root.playbackState === MpvItem.PlaybackState.Loading && root.isRemoteUrl))
        anchors.centerIn: parent
        radius: Kirigami.Units.cornerRadius
        width: root.width > size ? size : root.width - 10
        height: root.height > size ? size : root.height - 10
        color: play ? Qt.alpha(Kirigami.Theme.backgroundColor, 0.6) : "transparent"

        ColumnLayout {
            anchors.centerIn: parent

            Image {
                id: loadingIcon

                property int spriteSize: {
                    const _paddedMaxHeight = root.height - Kirigami.Units.largeSpacing * 2 - loadingText.implicitHeight
                    const _clampedHeight = Math.min(Kirigami.Units.iconSizes.enormous, _paddedMaxHeight)
                    return Math.max(Kirigami.Units.iconSizes.small, _clampedHeight)
                }

                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: spriteSize
                Layout.preferredHeight: spriteSize
                source: "qrc:/data/icons/256-apps-flownexplayer.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                opacity: loadingIndicator.play ? 1.0 : 0.85

                SequentialAnimation on opacity {
                    running: loadingIndicator.visible && loadingIndicator.play
                    loops: Animation.Infinite
                    NumberAnimation { from: 1.0; to: 0.45; duration: 650; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.45; to: 1.0; duration: 650; easing.type: Easing.InOutSine }
                }
            }

            Text {
                id: loadingText

                text: KI18n.i18nc("@label:title", "Loading…")
                visible: loadingIndicator.play
                color: ThemeResolver.white
                font {
                    bold: true
                    pixelSize: 16
                }

                Layout.alignment: Qt.AlignHCenter
            }
        }
    }
}
