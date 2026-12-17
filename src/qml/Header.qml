/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQml

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.flownexplayer
import org.kde.flownexplayer.settings

ToolBar {
    id: root

    required property MpvVideo m_mpv
    required property MenuBarLoader m_menuBarLoader

    property bool isSmallSize: width < 600
    property int buttonSize: ThemeResolver.iconSize
    property bool pinned: false
    property bool menuOpen: false
    property bool playlistOpen: false

    readonly property string fileType: {
        const url = root.m_mpv.currentUrl.toString()
        const clean = url.split("?")[0].split("#")[0]
        const name = clean.split("/").pop()
        const dot = name.lastIndexOf(".")
        return dot >= 0 ? name.slice(dot + 1).toUpperCase() : ""
    }
    readonly property string contentTitle: {
        const url = root.m_mpv.currentUrl.toString()
        const clean = url.split("?")[0].split("#")[0]
        const name = decodeURIComponent(clean.split("/").pop())
        const dot = name.lastIndexOf(".")
        const title = dot > 0 ? name.slice(0, dot) : (root.m_mpv.mediaTitle || name)
        const playlist = root.m_mpv.playlistsManager ? root.m_mpv.playlistsManager.activePlaylist : null
        let prefix = ""
        if (playlist && playlist.itemCount > 1) {
            const playing = playlist.getPlayingItem()
            if (playing >= 0) {
                prefix = "[" + (playing + 1) + "/" + playlist.itemCount + "]"
            }
        }
        return (prefix + " " + title).trim()
    }
    readonly property bool hasMedia: root.m_mpv.currentUrl.toString() !== ""
                                      && root.m_mpv.playbackState !== MpvItem.PlaybackState.Stopped
                                      && root.m_mpv.mediaTitle !== ""

    position: ToolBar.Header
    padding: 0
    spacing: 0
    implicitHeight: ThemeResolver.toolbarHeight

    background: Rectangle {
        color: ThemeResolver.black

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            anchors.topMargin: 2
            anchors.bottomMargin: 1
            radius: 0
            color: ThemeResolver.gray900
        }
    }

    function togglePin() : void {
        root.pinned = !root.pinned
        const appWindow = root.Window.window
        if (!appWindow) {
            return
        }
        if (root.pinned) {
            appWindow.flags = appWindow.flags | Qt.WindowStaysOnTopHint
        } else {
            appWindow.flags = appWindow.flags & ~Qt.WindowStaysOnTopHint
        }
        if (appWindow.visible) {
            appWindow.show()
        }
    }

    function toggleMaximize() : void {
        const appWindow = root.Window.window
        if (!appWindow) {
            return
        }
        if (appWindow.visibility === Window.Maximized) {
            appWindow.showNormal()
        } else {
            appWindow.showMaximized()
        }
    }

    function resizeWindow(edges: int) : void {
        const appWindow = root.Window.window
        if (!appWindow || !GeneralSettings.compactFlatTheme) {
            return
        }
        if (appWindow.visibility === Window.Maximized || appWindow.visibility === Window.FullScreen) {
            return
        }
        appWindow.startSystemResize(edges)
    }

    readonly property bool resizeEnabled: GeneralSettings.compactFlatTheme

    component HeaderButton: Item {
        id: button

        property url iconSource
        property int iconWidth: 11
        property int iconHeight: 11
        property int horizontalPadding: 8
        property color iconColor: ThemeResolver.muted
        property color activeColor: ThemeResolver.accent
        property bool active: false
        property string tooltipText: ""

        signal clicked()

        implicitWidth: iconWidth + horizontalPadding * 2
        implicitHeight: ThemeResolver.toolbarHeight

        Rectangle {
            anchors.fill: parent
            radius: 0
            color: buttonMouseArea.containsMouse
                   ? ThemeResolver.surfaceHover
                   : "transparent"
        }

        FlownexIcon {
            anchors.centerIn: parent
            width: button.iconWidth
            height: button.iconHeight
            source: button.iconSource
            color: button.active
                   ? button.activeColor
                   : (buttonMouseArea.containsMouse ? ThemeResolver.white : button.iconColor)
        }

        MouseArea {
            id: buttonMouseArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    // Empty area of the title bar can be used to drag the frameless window.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onPressed: function(mouse) {
            if (mouse.button !== Qt.LeftButton) {
                return
            }
            const appWindow = root.Window.window
            if (!appWindow) {
                return
            }
            if (appWindow.visibility !== Window.Maximized) {
                appWindow.startSystemMove()
            }
        }
        onDoubleClicked: root.toggleMaximize()
    }

    RowLayout {
        id: headerRow

        anchors.fill: parent
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        anchors.topMargin: 2
        anchors.bottomMargin: 1
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0
            clip: true

            // "Flownex Player" menu button
            Item {
                id: menuButton

                Layout.preferredWidth: menuContent.implicitWidth + 24
                Layout.fillHeight: true

                Rectangle {
                    anchors.fill: parent
                    radius: 0
                    color: root.menuOpen
                           ? ThemeResolver.menuHoverBackground
                           : (menuMouseArea.containsMouse ? ThemeResolver.surfaceHover : "transparent")
                }

                RowLayout {
                    id: menuContent

                    anchors.centerIn: parent
                    spacing: 6

                    Image {
                        source: "qrc:/data/icons/64-apps-flownexplayer.png"
                        Layout.preferredWidth: 16
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }

                    Text {
                        text: "Flownex Player"
                        color: menuMouseArea.containsMouse || root.menuOpen
                               ? ThemeResolver.accent
                               : ThemeResolver.textSecondary
                        font.pixelSize: 13
                    }

                    FlownexIcon {
                        source: "qrc:/flownex-icons/chevron_down.svg"
                        sourceWidth: 9
                        sourceHeight: 5
                        Layout.preferredWidth: 9
                        Layout.preferredHeight: 5
                        color: menuMouseArea.containsMouse || root.menuOpen
                               ? ThemeResolver.accent
                               : ThemeResolver.muted
                    }
                }

                MouseArea {
                    id: menuMouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.menuOpen = !root.menuOpen
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: ThemeResolver.black
            }

            // Current content info
            RowLayout {
                visible: root.hasMedia
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 9
                spacing: 0
                clip: true

                Text {
                    text: root.fileType
                    color: ThemeResolver.white
                    opacity: 0.7
                    font.pixelSize: 14
                    visible: text.length > 0
                }

                Rectangle {
                    visible: root.fileType.length > 0
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 10
                    Layout.leftMargin: 6
                    Layout.rightMargin: 6
                    color: ThemeResolver.black500
                }

                Text {
                    text: root.contentTitle
                    color: ThemeResolver.white
                    opacity: 0.7
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    Layout.fillWidth: true
                    Layout.rightMargin: 12
                }
            }
        }

        RowLayout {
            id: windowActions

            Layout.alignment: Qt.AlignRight
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: ThemeResolver.black
            }

            Item { Layout.preferredWidth: 10; Layout.fillHeight: true }

            HeaderButton {
                iconSource: "qrc:/flownex-icons/pin_down.svg"
                iconWidth: 11
                iconHeight: 16
                horizontalPadding: 8
                active: root.pinned
                onClicked: root.togglePin()
            }

            Item { Layout.preferredWidth: 10; Layout.fillHeight: true }

            HeaderButton {
                iconSource: "qrc:/flownex-icons/minimize.svg"
                iconWidth: 11
                iconHeight: 3
                horizontalPadding: 8
                onClicked: {
                    const appWindow = root.Window.window
                    if (appWindow) {
                        appWindow.showMinimized()
                    }
                }
            }

            Item { Layout.preferredWidth: 10; Layout.fillHeight: true }

            HeaderButton {
                iconSource: "qrc:/flownex-icons/maximize.svg"
                iconWidth: 14
                iconHeight: 13
                horizontalPadding: 8
                onClicked: root.toggleMaximize()
            }

            Item { Layout.preferredWidth: 10; Layout.fillHeight: true }

            HeaderButton {
                iconSource: "qrc:/flownex-icons/fullscreen.svg"
                iconWidth: 12
                iconHeight: 11
                horizontalPadding: 0
                onClicked: FlownexPlayerApp.actions.toggleFullscreenAction.trigger()
            }

            Item { Layout.preferredWidth: 10; Layout.fillHeight: true }

            HeaderButton {
                iconSource: "qrc:/flownex-icons/close.svg"
                iconWidth: 11
                iconHeight: 11
                horizontalPadding: 8
                onClicked: {
                    const appWindow = root.Window.window
                    if (appWindow) {
                        appWindow.close()
                    }
                }
            }

            Item { Layout.preferredWidth: 9; Layout.fillHeight: true }
        }
    }


    // Resize handles along the frameless window top edge and corners.
    MouseArea {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 4
        z: 10
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.resizeEnabled
        cursorShape: enabled ? Qt.SizeVerCursor : Qt.ArrowCursor
        onPressed: root.resizeWindow(Qt.TopEdge)
    }
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        width: 4
        height: parent.height
        z: 10
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.resizeEnabled
        cursorShape: enabled ? Qt.SizeHorCursor : Qt.ArrowCursor
        onPressed: root.resizeWindow(Qt.LeftEdge)
    }
    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        width: 4
        height: parent.height
        z: 10
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.resizeEnabled
        cursorShape: enabled ? Qt.SizeHorCursor : Qt.ArrowCursor
        onPressed: root.resizeWindow(Qt.RightEdge)
    }
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        width: 8
        height: 8
        z: 11
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.resizeEnabled
        cursorShape: enabled ? Qt.SizeFDiagCursor : Qt.ArrowCursor
        onPressed: root.resizeWindow(Qt.LeftEdge | Qt.TopEdge)
    }
    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        width: 8
        height: 8
        z: 11
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.resizeEnabled
        cursorShape: enabled ? Qt.SizeBDiagCursor : Qt.ArrowCursor
        onPressed: root.resizeWindow(Qt.RightEdge | Qt.TopEdge)
    }

    FlatMenu {
        id: titleMenu

        parent: root
        x: 2
        y: root.height
        width: 240
        visible: root.menuOpen
        modal: true
        closePolicy: Popup.CloseOnReleaseOutside
        onClosed: root.menuOpen = false

        FlatMenuItem { action: FlownexPlayerApp.actions.openFileAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.openFolderAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.openUrlAction }

        FlatMenuSeparator {}

        SubtitlesMenu {
            m_mpv: root.m_mpv
            title: KI18n.i18nc("@title:menu", "Subtitles")
        }
        AudioMenu {
            m_mpv: root.m_mpv
            title: KI18n.i18nc("@title:menu", "Audio")
        }

        FlatMenuSeparator {}

        PlaybackMenu {
            title: KI18n.i18nc("@title:menu", "Playback")
        }
        ViewMenu {
            title: KI18n.i18nc("@title:menu", "View")
        }
        VideoMenu {
            title: KI18n.i18nc("@title:menu", "Video")
        }

        FlatMenuSeparator {}

        FlatMenuItem {
            action: FlownexPlayerApp.actions.togglePlaylistAction
            checkable: true
            checked: root.playlistOpen
        }
        FlatMenuItem {
            action: FlownexPlayerApp.actions.toggleFullscreenAction
            checkable: true
            checked: root.Window.window ? root.Window.window.visibility === Window.FullScreen : false
        }
        FlatMenuItem { action: FlownexPlayerApp.actions.configureAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.configureShortcutsAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.aboutFlownexPlayerAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.quitApplicationAction }
    }

    state: {
        const mainWindow = Window.window as Main
        if (!mainWindow.isFullScreen() && (GeneralSettings.showHeader || GeneralSettings.compactFlatTheme)) {
            return "visible"
        } else {
            return "hidden"
        }
    }

    onVisibleChanged: {
        const mainWindow = Window.window as Main
        mainWindow.resizeWindow()
    }

    states: [
        State {
            name: "hidden"
            PropertyChanges {
                root.height: 0
                root.opacity: 0
                root.visible: false
            }
        },
        State {
            name : "visible"
            PropertyChanges {
                root.height: root.implicitHeight
                root.opacity: 1
                root.visible: true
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
                        target: root
                        property: "opacity"
                        duration: Kirigami.Units.veryShortDuration
                        easing.type: Easing.Linear
                    }
                    NumberAnimation {
                        target: root
                        property: "height"
                        duration: Kirigami.Units.veryShortDuration
                        easing.type: Easing.Linear
                    }
                }
                PropertyAction {
                    target: root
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
                    target: root
                    property: "visible"
                    value: true
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: root
                        property: "height"
                        duration: Kirigami.Units.veryShortDuration
                        easing.type: Easing.Linear
                    }
                    NumberAnimation {
                        target: root
                        property: "opacity"
                        duration: Kirigami.Units.veryShortDuration
                        easing.type: Easing.Linear
                    }
                }
            }
        }
    ]
}
