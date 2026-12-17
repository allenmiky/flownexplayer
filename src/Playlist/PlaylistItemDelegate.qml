/*
 * SPDX-FileCopyrightText: 2025 Muhammet Sadık Uğursoy <sadikugursoy@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Shapes

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer
import org.kde.flownexplayer.settings

Item {
    id: root

    required property int index
    required property string rowNumber
    required property string title
    required property string titleWithFallback
    required property string name
    required property string nameWithFallbackRole
    required property double duration
    required property string formattedDuration
    required property string path
    required property bool isLocal
    required property bool isPlaying
    required property bool isSelected
    required property bool isWatched
    required property string section
    required property string fileType
    required property real playbackPosition

    required property MpvVideo m_mpv
    required property PlaylistsManager playlistsManager

    property alias contentItem: contentItem.data
    property alias dragRect: backgroundRect
    property bool compactTheme: GeneralSettings.compactFlatTheme
    property real alpha: (PlaylistSettings.overlayVideo && !GeneralSettings.compactFlatTheme) ? 0.6 : 1
    property bool hovered: hoverHandler.hovered
    readonly property bool watchedHighlight: !root.isPlaying && (root.isWatched || root.playbackPosition > 0)

    height: implicitHeight
    implicitWidth: ListView.view.width

    states: [
        State {
            name: "Normal";
        },
        State {
            name: "Highlighted"; when: root.isPlaying && !(hoverHandler.hovered || root.isSelected)
        },
        State {
            name: "Hovered"; when: hoverHandler.hovered && !root.isSelected
        },
        State {
            name: "Selected"; when: root.isSelected
        }
    ]

    SequentialAnimation {
        id: removeAnimation

        PropertyAction { target: root; property: "ListView.delayRemove"; value: true }

        ParallelAnimation {
            NumberAnimation { target: root; property: "height"; to: 0; duration: Kirigami.Units.shortDuration }
            NumberAnimation { target: root; property: "opacity"; to: 0; duration: Kirigami.Units.shortDuration }
        }

        PropertyAction { target: root; property: "ListView.delayRemove"; value: false }

        onFinished: {
            root.opacity = 1.0
            root.height = Qt.binding(function() { return root.implicitHeight })
        }
    }

    ListView.onRemove: {
        removeAnimation.start()
    }

    ContextMenu.menu: PlaylistItemContextMenu {
        index: root.index
        isLocal: root.isLocal
        playlistsManager: root.playlistsManager
        onOpened: {
            if (root.ListView.view && root.ListView.view.activeContextMenus !== undefined) {
                root.ListView.view.activeContextMenus += 1
            }
        }
        onClosed: {
            if (root.ListView.view && root.ListView.view.activeContextMenus !== undefined) {
                root.ListView.view.activeContextMenus = Math.max(0, root.ListView.view.activeContextMenus - 1)
            }
        }
    }
    ContextMenu.onRequested: root.selectItem(root.index, PlaylistFilterProxyModel.Single)

    Rectangle {
        id: backgroundRect

        width: root.width
        height: root.height

        Kirigami.Theme.colorSet: Kirigami.Theme.View

        color: {
            if (root.compactTheme) {
                if (root.state === "Selected") {
                    return Qt.alpha(ThemeResolver.accent, 0.22)
                }
                if (root.state === "Hovered") {
                    return ThemeResolver.menuHoverBackground
                }
                if (root.isPlaying) {
                    return ThemeResolver.menuHoverBackground
                }
                if (root.watchedHighlight) {
                    return Qt.alpha(ThemeResolver.playlistActiveBlue, 0.10)
                }
                return "transparent"
            }
            if (root.state === "Selected") {
                return Qt.alpha(ThemeResolver.accent, 0.24)
            }
            if (root.state === "Hovered") {
                return Qt.alpha(ThemeResolver.accent, 0.14)
            }
            if (root.state === "Highlighted") {
                return Qt.rgba(0, 0, 0, 0.2)
            }
            if (root.watchedHighlight) {
                return Qt.alpha(ThemeResolver.playlistActiveBlue, 0.10)
            }
            return "transparent"
        }

        Rectangle {
            visible: root.isPlaying || root.state === "Selected" || root.watchedHighlight
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            color: root.isPlaying
                   ? ThemeResolver.playlistActiveBlue
                   : (root.state === "Selected"
                      ? ThemeResolver.accent
                      : Qt.alpha(ThemeResolver.playlistActiveBlue, 0.7))
        }

        // Derived items must override this
        Item {
            id: contentItem
        }
    }

    DropArea {
        id: itemDropArea

        anchors.fill: parent
        keys: ["text/uri-list"]

        onDropped: function (drop) {
            if (!containsDrag) {
                return
            }
            root.playlistsManager.visiblePlaylist.addFilesAndFolders(drop.urls, PlaylistModel.Insert, root.index)
        }
    }

    Shape {
        visible: itemDropArea.containsDrag
        antialiasing: true
        z: 1
        ShapePath {
            id: shape

            property int arrowWidth: 6
            property int arrowHeight: 6
            property int centerThickness: 1
            property int listViewSpacing: root.ListView?.view.spacing
            strokeWidth: 0
            startX: 0
            startY: 0
            fillColor: Kirigami.Theme.highlightColor
            /* Order of PathLines:
              8\                  /5
              | \                / |
              |  7--------------6  |
              |  2--------------3  |
              | /                \ |
              1/                  \4
            */
            PathLine {
                x: 0;
                y: shape.arrowHeight
            }
            PathLine {
                x: shape.arrowWidth
                y: shape.centerThickness
            }
            PathLine {
                x: root.width - shape.arrowWidth
                y: shape.centerThickness
            }
            PathLine {
                x: root.width;
                y: shape.arrowHeight
            }
            PathLine {
                x: root.width;
                y: -(shape.arrowHeight + shape.listViewSpacing)
            }
            PathLine {
                x: root.width - shape.arrowWidth;
                y: -(shape.centerThickness + shape.listViewSpacing)
            }
            PathLine {
                x: shape.arrowWidth;
                y: -(shape.centerThickness + shape.listViewSpacing)
            }
            PathLine {
                x: 0;
                y: -(shape.arrowHeight + shape.listViewSpacing)
            }
        }
    }

    TapHandler {
        id: tapHandler
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onSingleTapped: function(eventPoint, mouseButton) {
            switch (mouseButton) {
            case Qt.LeftButton:
                switch (point.modifiers) {
                case Qt.ControlModifier:
                    root.selectItem(root.index, PlaylistFilterProxyModel.Toggle)
                    break
                case Qt.ShiftModifier:
                    root.selectItem(root.index, PlaylistFilterProxyModel.Range)
                    break
                case Qt.AltModifier:
                    root.selectItem(root.index, PlaylistFilterProxyModel.ClearSingle)
                    break
                default:
                    if (PlaylistSettings.openWithSingleClick) {
                        setPlayingItem(root.index)
                        Models.recentFilesModel.addRecentFile(root.playlistsManager.activeItemPath(), RecentFilesModel.OpenedFrom.Playlist)
                    }
                    root.selectItem(root.index, PlaylistFilterProxyModel.ClearSingle)
                    break
                }
                break
           case Qt.MiddleButton:
                scrollToPlayingItem()
                break
            }
        }

        onDoubleTapped: function(eventPoint, mouseButton) {
            if (mouseButton === Qt.LeftButton) {
                if (!PlaylistSettings.openWithSingleClick) {
                    setPlayingItem(root.index)
                    root.selectItem(root.index, PlaylistFilterProxyModel.ClearSingle)
                    Models.recentFilesModel.addRecentFile(root.playlistsManager.activeItemPath(), RecentFilesModel.OpenedFrom.Playlist)
                }
            }
        }

        function scrollToPlayingItem() {
            if (root.playlistsManager.visiblePlaylist === root.playlistsManager.activePlaylist) {
                const index = root.playlistsManager.visiblePlaylist.getPlayingItem()
                root.ListView.view.positionViewAtIndex(index, ListView.Beginning)
            }
        }

        function setPlayingItem(pIndex) {
            root.playlistsManager.visiblePlaylist.setPlayingItem(pIndex)
        }
    }

    HoverHandler {
        id: hoverHandler
    }

    function getLabelColor() {
        if (root.compactTheme) {
            if (root.state === "Hovered" || root.state === "Selected") {
                return ThemeResolver.accent
            }
            if (root.isPlaying) {
                return ThemeResolver.playlistActiveBlue
            }
            if (root.watchedHighlight) {
                return Qt.lighter(ThemeResolver.playlistActiveBlue, 1.32)
            }
            return ThemeResolver.textSecondary
        }
        if (root.state === "Highlighted"
                || root.state === "Hovered"
                || root.state === "Selected") {
            return ThemeResolver.accent
        }
        if (root.watchedHighlight) {
            return Qt.lighter(ThemeResolver.playlistActiveBlue, 1.32)
        }
        return ThemeResolver.muted
    }

    function getIconColor() {
        if (root.compactTheme) {
            if (root.state === "Hovered" || root.state === "Selected") {
                return ThemeResolver.accent
            }
            if (root.isPlaying) {
                return ThemeResolver.playlistActiveBlue
            }
            if (root.watchedHighlight) {
                return Qt.lighter(ThemeResolver.playlistActiveBlue, 1.25)
            }
            return ThemeResolver.muted
        }
        if (root.state === "Highlighted"
                || root.state === "Hovered"
                || root.state === "Selected") {
            return ThemeResolver.accent
        }
        if (root.watchedHighlight) {
            return Qt.lighter(ThemeResolver.playlistActiveBlue, 1.25)
        }
        return ThemeResolver.white
    }

    function getFontSize() {
        if (Window.window === null) {
            return root.compactTheme ? 12 : 14
        }

        const mainWindow = Window.window as Main
        if (mainWindow.isFullScreen() && PlaylistSettings.bigFontFullscreen) {
            return root.compactTheme ? 16 : 19
        } else {
            return root.compactTheme ? 12 : 14
        }
    }

    function moveItems(pFrom, pTo) {
        root.playlistsManager.visiblePlaylist.moveItems(pFrom, pTo)
    }

    function selectItem(pIndex, pSelectionType) {
        root.playlistsManager.visiblePlaylist.selectItem(pIndex, pSelectionType)
    }

    function cacheItem() {
        // ListView::reuseItems=true, pools invisible items. During a drag, sometimes
        // the dragged item gets out of vision and pooled, breaking the drag behaviour.
        // This prevents pooling of the dragged item.
        ListView.view.currentIndex = index
    }
}
