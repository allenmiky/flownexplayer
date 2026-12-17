/*
 * SPDX-FileCopyrightText: 2023 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2025 Muhammet Sadık Uğursoy <sadikugursoy@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import QtQuick.Dialogs

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.flownexplayer
import org.kde.flownexplayer.playlist
import org.kde.flownexplayer.utilities
import org.kde.flownexplayer.settings
import org.kde.flownexplayer.youtube

ResizeablePage {
    id: root

    required property MpvVideo m_mpv
    property alias advancedSortWindow: advancedSortWindow
    property alias scrollPositionTimer: scrollPositionTimer
    property alias playlistView: playlistView

    property PlaylistsManager manager: PlaylistsManager {}
    readonly property bool keepOpen: playlistHover.hovered
                                     || root.borderHovered
                                     || addMenu.visible
                                     || delMenu.visible
                                     || sortMenu.visible
                                     || addUrlPopup.visible
                                     || addPlaylistPopup.visible
                                     || playlistViewContextMenu.visible
                                     || playlistView.activeContextMenus > 0
                                     || playlistSearchInput.activeFocus

    HoverHandler {
        id: playlistHover
    }

    edge: PlaylistSettings.position === "right" ? Qt.RightEdge : Qt.LeftEdge
    customWidth: PlaylistSettings.playlistWidth
    width: limitWidth(customWidth * fsScale)

    function limitWidth(pWidth) {
        const minVideoWidth = GeneralSettings.compactFlatTheme ? 420 : 200
        return Math.min(Math.max(pWidth, 250), Math.max(250, mainWindowWidth - minVideoWidth))
    }

    onResize: function (delta) {
        // invert the drag delta when the playlist is anchored to the right
        // dragging left (pX is negative) expands a right-aligned playlist, but shrinks a left-aligned one
        const widthDelta = root.edge === Qt.RightEdge ? delta * -1 : delta;
        root.customWidth = root.limitWidth(root.customWidth + widthDelta)
    }

    onSaveWidth: {
        PlaylistSettings.playlistWidth = root.customWidth ? root.customWidth : 250
        PlaylistSettings.save()
    }

    state: PlaylistSettings.rememberState
           ? (PlaylistSettings.visible ? "visible" : "hidden")
           : "hidden"

    onStateChanged: {
        PlaylistSettings.visible = state === "visible" ? true : false
        PlaylistSettings.save()
    }

    PlaylistAdvancedSortWindow {
        id: advancedSortWindow

        playlistsManager: root.manager
    }

    header: ToolBar {
        id: toolbar

        visible: PlaylistSettings.showToolbar || GeneralSettings.compactFlatTheme

        padding: 0
        spacing: 0
        implicitHeight: contentLayout.implicitHeight
        background: Rectangle {
            color: FlownexPlayerTheme.gray800

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: FlownexPlayerTheme.borderSubtle
            }
        }

        ColumnLayout {
            id: contentLayout

            anchors.fill: parent
            spacing: 0

            // Flownex Player-style "Playlist" header bar (matches main Header height)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                color: FlownexPlayerTheme.black
                clip: true

                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 2
                    anchors.rightMargin: 2
                    anchors.bottomMargin: 1
                    color: FlownexPlayerTheme.gray900

                    Text {
                        id: playlistHeaderText

                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: KI18n.i18nc("@label:title", "Playlist")
                        color: FlownexPlayerTheme.white
                        font.pixelSize: 13
                    }

                    Item {
                        id: closePlaylistButton

                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 28

                        Rectangle {
                            anchors.fill: parent
                            color: closePlaylistMouse.pressed
                                   ? FlownexPlayerTheme.surfacePressed
                                   : (closePlaylistMouse.containsMouse ? FlownexPlayerTheme.surfaceHover : "transparent")
                        }

                        FlownexIcon {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            source: "qrc:/flownex-icons/close.svg"
                            color: closePlaylistMouse.containsMouse ? FlownexPlayerTheme.white : FlownexPlayerTheme.muted
                        }

                        MouseArea {
                            id: closePlaylistMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.state = "hidden"
                        }
                    }
                }
            }

            // Album / playlist tabs strip
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                color: FlownexPlayerTheme.tabInactive
                clip: true

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: FlownexPlayerTheme.black
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.rightMargin: 2
                    spacing: 0

                    PlaylistTabBar {
                        id: playlistTabView

                        clip: true
                        currentIndex: root.manager.visibleIndex
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28
                        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                        onCurrentIndexChanged: {
                            root.manager.visibleIndex = currentIndex
                        }

                        Repeater {
                            model: root.manager
                            delegate: PlaylistTabDelegate {
                                playlistsManager: root.manager
                            }
                        }
                    }

                    Item {
                        id: addPlaylistButton

                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 28

                        Rectangle {
                            anchors.left: parent.left
                            width: 1
                            height: parent.height
                            color: FlownexPlayerTheme.black
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: FlownexPlayerTheme.black
                        }
                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 1
                            anchors.bottomMargin: 1
                            color: addPlaylistMouseArea.pressed
                                   ? FlownexPlayerTheme.surfacePressed
                                   : (addPlaylistMouseArea.containsMouse ? FlownexPlayerTheme.tabHover : "transparent")
                        }

                        FlownexIcon {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            source: "qrc:/flownex-icons/plus.svg"
                            color: addPlaylistMouseArea.containsMouse ? FlownexPlayerTheme.white : FlownexPlayerTheme.muted
                        }

                        MouseArea {
                            id: addPlaylistMouseArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (addPlaylistPopup.opened) {
                                    addPlaylistPopup.close()
                                } else {
                                    addPlaylistPopup.open()
                                }
                            }
                        }

                        ToolTip {
                            text: KI18n.i18nc("@action:button", "Add new playlist")
                            delay: FlownexPlayerApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                            visible: addPlaylistMouseArea.containsMouse
                                     && (GeneralSettings.showExplanatoryToolTips || FlownexPlayerApp.isAltKeyPressed)
                        }
                    }
                }
            }

            Kirigami.ActionToolBar {
                visible: !GeneralSettings.compactFlatTheme
                Layout.fillWidth: true
                ActionGroup { id: sortOrderGroup }
                ActionGroup { id: sortPresetGroup }
                actions: [
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Search")
                        icon.name: "search"
                        icon.width: root.buttonSize
                        icon.height: root.buttonSize
                        displayHint: Kirigami.DisplayHint.KeepVisible
                        displayComponent: Kirigami.SearchField {
                            id: searchComponent

                            delaySearch: false
                            width: 110

                            onAccepted: {
                                root.manager.visiblePlaylist.searchText = text
                                playlistView.positionViewAtIndex(0, ListView.Beginning)
                            }

                            Component.onCompleted: {
                                text = root.manager.visiblePlaylist.searchText
                            }
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Add…")
                        displayHint: Kirigami.DisplayHint.KeepVisible
                        icon.name: "list-add"
                        icon.width: root.buttonSize
                        icon.height: root.buttonSize
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Folder")
                            onTriggered: {
                                const item = folderDialogComponent.createObject(root)
                                const folderDialog = item as FolderDialog
                                folderDialog.open()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Files")
                            onTriggered: {
                                fileDialog.fileType = "video"
                                fileDialog.fileMode = FileDialog.OpenFiles
                                fileDialog.open()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "URL")
                            onTriggered: {
                                if (addUrlPopup.opened) {
                                    addUrlPopup.close()
                                } else {
                                    addUrlPopup.open()
                                }
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Playlist")
                            onTriggered: {
                                fileDialog.fileType = "playlist"
                                fileDialog.fileMode = FileDialog.OpenFile
                                fileDialog.open()
                            }
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Sort")
                        displayHint: Kirigami.DisplayHint.KeepVisible
                        icon.name: "view-sort"
                        icon.width: root.buttonSize
                        icon.height: root.buttonSize

                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Ascending")
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortOrder === Qt.AscendingOrder

                            icon {
                                name: "view-sort-ascending-name"
                                width: root.buttonSize
                                height: root.buttonSize
                            }

                            onTriggered: {
                                root.manager.visiblePlaylist.sortOrder = Qt.AscendingOrder
                            }

                            ActionGroup.group: sortOrderGroup
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Descending")
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortOrder === Qt.DescendingOrder

                            icon {
                                name: "view-sort-descending-name"
                                width: root.buttonSize
                                height: root.buttonSize
                            }
                            onTriggered: {
                                root.manager.visiblePlaylist.sortOrder = Qt.DescendingOrder
                            }

                            ActionGroup.group: sortOrderGroup
                        }

                        Kirigami.Action {
                            separator: true
                        }

                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.None
                            text: KI18n.i18nc("@action:button", "None")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.None
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.FileName
                            text: KI18n.i18nc("@action:button", "File Name")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.FileName
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Title
                            text: KI18n.i18nc("@action:button", "Title")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Title
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Duration
                            text: KI18n.i18nc("@action:button", "Duration")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Duration
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Date
                            text: KI18n.i18nc("@action:button", "Modified Date")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Date
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.FileSize
                            text: KI18n.i18nc("@action:button", "File Size")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.FileSize
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.TrackNo
                            text: KI18n.i18nc("@action:button, as in 'Track no on a Audio CD', not 'subtitle track'", "Track No")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.TrackNo
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.SampleRate
                            text: KI18n.i18nc("@action:button", "Sample Rate")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.SampleRate
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Bitrate
                            text: KI18n.i18nc("@action:button", "Bitrate")

                            onTriggered: {
                                root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Bitrate
                            }
                            ActionGroup.group: sortPresetGroup
                        }

                        Kirigami.Action {
                            separator: true
                        }

                        Kirigami.Action {
                            checkable: true
                            checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Custom
                            text: KI18n.i18nc("@action:button", "Custom…")

                            onTriggered: {
                                root.advancedSortWindow.open()
                                root.manager.visiblePlaylist.itemsSorted()
                            }
                            ActionGroup.group: sortPresetGroup
                        }
                    },

                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Playback")
                        icon.name: "media-playback-start"
                        icon.width: root.buttonSize
                        icon.height: root.buttonSize
                        displayHint: Kirigami.DisplayHint.KeepVisible
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Repeat playlist")
                            icon.name: "media-playlist-repeat"
                            autoExclusive: true
                            checkable: true
                            checked: PlaylistSettings.playbackBehavior === "RepeatPlaylist"
                            onTriggered: {
                                PlaylistSettings.playbackBehavior = "RepeatPlaylist"
                                PlaylistSettings.save()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Stop after last item")
                            autoExclusive: true
                            checkable: true
                            checked: PlaylistSettings.playbackBehavior === "StopAfterLast"
                            onTriggered: {
                                PlaylistSettings.playbackBehavior = "StopAfterLast"
                                PlaylistSettings.save()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Repeat item")
                            autoExclusive: true
                            checkable: true
                            checked: PlaylistSettings.playbackBehavior === "RepeatItem"
                            icon.name: "media-playlist-repeat-song"
                            onTriggered: {
                                PlaylistSettings.playbackBehavior = "RepeatItem"
                                PlaylistSettings.save()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Stop after item")
                            autoExclusive: true
                            checkable: true
                            checked: PlaylistSettings.playbackBehavior === "StopAfterItem"
                            onTriggered: {
                                PlaylistSettings.playbackBehavior = "StopAfterItem"
                                PlaylistSettings.save()
                            }
                        }
                        Kirigami.Action {
                            text: KI18n.i18nc("@action:button", "Random Playback")
                            checkable: true
                            enabled: ["StopAfterLast", "RepeatPlaylist"].includes(PlaylistSettings.playbackBehavior)
                            checked: PlaylistSettings.randomPlayback
                            icon.name: "randomize"
                            onTriggered: {
                                PlaylistSettings.randomPlayback = checked
                                PlaylistSettings.save()
                            }
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Clear")
                        icon.name: "edit-clear-all"
                        displayHint: Kirigami.DisplayHint.AlwaysHide
                        onTriggered: {
                            root.manager.visiblePlaylist.clear()
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:button", "Save As")
                        icon.name: "document-save-as"
                        displayHint: Kirigami.DisplayHint.AlwaysHide
                        onTriggered: {
                            fileDialog.fileType = "playlist"
                            fileDialog.fileMode = FileDialog.SaveFile
                            fileDialog.open()
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action:inmenu", "Update all metadata")
                        icon.name: "view-refresh"
                        displayHint: Kirigami.DisplayHint.AlwaysHide
                        enabled: !root.manager.visiblePlaylist.isUpdatingMetadata
                        onTriggered: {
                            root.manager.visiblePlaylist.updateMetadata()
                        }
                        tooltip: (GeneralSettings.showExplanatoryToolTips || FlownexPlayerApp.isAltKeyPressed)
                                 ? KI18n.i18nc("@info:tooltip", "Update metadata for all files in the playlist\n\n"+
                                               "Update metadata in the database with metadata inside the file.\n" +
                                               "Metadata is stored in the database for faster retrieval.")
                                 : ""
                    }
                ]
            }
        }
    }

    InputPopup {
        id: addUrlPopup

        x: Kirigami.Units.largeSpacing
        y: Kirigami.Units.largeSpacing
        width: toolbar.width - Kirigami.Units.largeSpacing * 2
        buttonText: KI18n.i18nc("@action:button", "Add")
        warningText: youtube.hasYoutubeDl()
                     ? ""
                     : KI18n.i18nc("@info", "Neither <a href=\"https://github.com/yt-dlp/yt-dlp\">yt-dlp</a> nor <a href=\"https://github.com/ytdl-org/youtube-dl\">youtube-dl</a> was found.")

        onSubmitted: function(url) {
            root.manager.visiblePlaylist.addItem(url, PlaylistModel.Append)
        }

        YouTube {
            id: youtube
        }
    }

    InputPopup {
        id: addPlaylistPopup

        x: Kirigami.Units.largeSpacing
        y: Kirigami.Units.largeSpacing
        width: toolbar.width - Kirigami.Units.largeSpacing * 2
        placeholderText: KI18n.i18nc("@placeholder", "playlist name")
        buttonText: KI18n.i18nc("@action:button", "Add")

        onSubmitted: function(plName) {
            root.manager.createNewPlaylist(plName)
        }
    }

    pageContent: [
        DropArea {
            id: playlistDropArea

            anchors.fill: playlistScrollView
            keys: ["text/uri-list"]

            onDropped: function(drop) {
                if (!containsDrag) {
                    return
                }
                root.manager.visiblePlaylist.addFilesAndFolders(drop.urls, PlaylistModel.Append)
            }
        },

        ScrollView {
            id: playlistScrollView

            z: 20
            anchors.fill: parent
            anchors {
                leftMargin: root.pageEdgeBorder.width
                rightMargin: root.pageEdgeBorder.width
            }

            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ListView {
                id: playlistView

                property bool startupScrollDone: false
                property int activeContextMenus: 0

                // set bottomMargin so that the footer doesn't block playlist items
                bottomMargin: GeneralSettings.compactFlatTheme ? 6 : 100

                model: root.manager.visiblePlaylist
                onModelChanged: {
                    Qt.callLater(root.manager.visiblePlaylist.refreshData)
                }

                reuseItems: true
                spacing: 0
                currentIndex: root.manager.visiblePlaylist.getPlayingItem()
                highlightFollowsCurrentItem: false

                moveDisplaced: Transition {
                    NumberAnimation {
                        properties: "y"
                        duration: Kirigami.Units.shortDuration
                    }
                }

                delegate: {
                    switch (PlaylistSettings.style) {
                    case "default":
                        return playlistItemSimple
                    case "withThumbnails":
                        return playlistItemWithThumbnail
                    default:
                        return playlistItemSimple
                    }
                }

                section {
                    property: "section"
                    delegate: PlaylistSectionDelegate {
                        model: root.manager.visiblePlaylist
                    }
                }

                onCountChanged: {
                    if (startupScrollDone || count <= 0) {
                        return
                    }
                    startupScrollDone = true
                    Qt.callLater(positionViewAtIndex, currentIndex, ListView.Beginning)
                }

                ContextMenu.menu: FlatMenu {
                    id: playlistViewContextMenu

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:inmenu", "Select All")
                        onClicked: root.manager.visiblePlaylist.selectItem(0, PlaylistFilterProxyModel.All)
                    }

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:inmenu", "Deselect All")
                        onClicked: root.manager.visiblePlaylist.selectItem(0, PlaylistFilterProxyModel.Clear)
                    }

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:inmenu", "Invert Selection")
                        onClicked: root.manager.visiblePlaylist.selectItem(0, PlaylistFilterProxyModel.Invert)
                    }

                    FlatMenuSeparator {}

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:inmenu", "Scroll to Playing Item")
                        onClicked: {
                            const index = root.manager.visiblePlaylist.getPlayingItem()
                            playlistView.positionViewAtIndex(index, ListView.Beginning)
                        }
                    }
                }

                TapHandler {
                    acceptedButtons: Qt.MiddleButton
                    onSingleTapped: function(eventPoint, mouseButton) {
                        const index = root.manager.visiblePlaylist.getPlayingItem()
                        playlistView.positionViewAtIndex(index, ListView.Beginning)
                    }
                }
            }
        },

        Component {
            id: playlistItemWithThumbnail
            PlaylistItemWithThumbnail {
                m_mpv: root.m_mpv
                playlistsManager: root.manager
            }
        },

        Component {
            id: playlistItemSimple
            PlaylistItem {
                m_mpv: root.m_mpv
                playlistsManager: root.manager
            }
        },

        // without a timer the scroll position is incorrect
        Timer {
            id: scrollPositionTimer

            interval: 100
            running: false
            repeat: false

            onTriggered: {
                playlistView.positionViewAtIndex(playlistView.model.playingVideo, ListView.Beginning)
            }
        },

        ShaderEffectSource {
            id: shaderEffect

            visible: PlaylistSettings.overlayVideo && !GeneralSettings.compactFlatTheme
            anchors.fill: playlistScrollView
            sourceItem: root.m_mpv
            sourceRect: {
                var rectTopLeftY = toolbar.visible ? toolbar.height : 0
                if (PlaylistSettings.position === "right") {
                    return Qt.rect(
                                root.x - root.m_mpv.x,
                                root.m_mpv.y + rectTopLeftY,
                                root.width,
                                root.height - rectTopLeftY
                                )
                } else {
                    return Qt.rect(
                                root.x,
                                rectTopLeftY,
                                root.width,
                                root.height - rectTopLeftY
                                )
                }
            }
        },

        FastBlur {
            visible: PlaylistSettings.overlayVideo && !GeneralSettings.compactFlatTheme
            anchors.fill: shaderEffect
            radius: 100
            source: shaderEffect
        }
    ]

    footer: ToolBar {
        id: compactPlaylistFooter

        visible: GeneralSettings.compactFlatTheme
        padding: 0
        spacing: 0
        implicitHeight: GeneralSettings.compactFlatTheme ? 31 : 0
        background: Rectangle {
            color: FlownexPlayerTheme.black

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.rightMargin: 2
                anchors.bottomMargin: 2
                color: FlownexPlayerTheme.gray900
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.topMargin: 1
            anchors.rightMargin: 2
            anchors.bottomMargin: 2
            anchors.leftMargin: 6
            anchors.right: parent.right
            spacing: 4

            FlatButton {
                id: playlistAddBtn

                text: KI18n.i18nc("@action:button", "ADD")
                onClicked: addMenu.popup(playlistAddBtn, 0, -addMenu.height)

                FlatMenu {
                    id: addMenu

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Files")
                        onTriggered: {
                            fileDialog.fileType = "video"
                            fileDialog.fileMode = FileDialog.OpenFiles
                            fileDialog.open()
                        }
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Folder")
                        onTriggered: {
                            const item = folderDialogComponent.createObject(root)
                            const folderDialog = item as FolderDialog
                            folderDialog.open()
                        }
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "URL")
                        onTriggered: addUrlPopup.open()
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Playlist")
                        onTriggered: {
                            fileDialog.fileType = "playlist"
                            fileDialog.fileMode = FileDialog.OpenFile
                            fileDialog.open()
                        }
                    }
                }
            }

            FlatButton {
                id: playlistDelBtn

                text: KI18n.i18nc("@action:button", "DEL")
                onClicked: {
                    if (root.manager.visiblePlaylist.selectionCount > 0) {
                        root.manager.visiblePlaylist.removeItems()
                    } else {
                        delMenu.popup(playlistDelBtn, 0, -delMenu.height)
                    }
                }

                FlatMenu {
                    id: delMenu

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:inmenu", "Remove Selected")
                        enabled: root.manager.visiblePlaylist.selectionCount > 0
                        onTriggered: root.manager.visiblePlaylist.removeItems()
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Clear")
                        onTriggered: root.manager.visiblePlaylist.clear()
                    }
                }
            }

            FlatButton {
                id: playlistSortBtn

                text: KI18n.i18nc("@action:button", "SORT")
                onClicked: sortMenu.popup(playlistSortBtn, 0, -sortMenu.height)

                FlatMenu {
                    id: sortMenu

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Ascending")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortOrder === Qt.AscendingOrder
                        onTriggered: root.manager.visiblePlaylist.sortOrder = Qt.AscendingOrder
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Descending")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortOrder === Qt.DescendingOrder
                        onTriggered: root.manager.visiblePlaylist.sortOrder = Qt.DescendingOrder
                    }

                    FlatMenuSeparator {}

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "None")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.None
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.None
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "File Name")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.FileName
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.FileName
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Title")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Title
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Title
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Duration")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Duration
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Duration
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Modified Date")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.Date
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.Date
                    }
                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "File Size")
                        checkable: true
                        isRadio: true
                        checked: root.manager.visiblePlaylist.sortPreset === PlaylistSortProxyModel.FileSize
                        onTriggered: root.manager.visiblePlaylist.sortPreset = PlaylistSortProxyModel.FileSize
                    }

                    FlatMenuSeparator {}

                    FlatMenuItem {
                        text: KI18n.i18nc("@action:button", "Custom…")
                        onTriggered: {
                            root.advancedSortWindow.open()
                            root.manager.visiblePlaylist.itemsSorted()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 20
                Layout.rightMargin: 6
                color: "#121212"
                radius: FlownexPlayerTheme.smallRadius
                border.width: 1
                border.color: playlistSearchInput.activeFocus ? FlownexPlayerTheme.black600 : "#2A2A2A"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 5
                    spacing: 4

                    TextInput {
                        id: playlistSearchInput

                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        color: FlownexPlayerTheme.white
                        selectionColor: FlownexPlayerTheme.accent
                        selectedTextColor: FlownexPlayerTheme.black
                        font.pixelSize: 11
                        clip: true
                        onTextChanged: root.manager.visiblePlaylist.searchText = text

                        Keys.onEscapePressed: {
                            text = ""
                            root.m_mpv.focus = true
                        }
                    }

                    Kirigami.Icon {
                        Layout.preferredWidth: 12
                        Layout.preferredHeight: 12
                        Layout.alignment: Qt.AlignVCenter
                        source: playlistSearchInput.text.length > 0 ? "edit-clear" : "search"
                        color: FlownexPlayerTheme.muted

                        MouseArea {
                            anchors.fill: parent
                            enabled: playlistSearchInput.text.length > 0
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: playlistSearchInput.text = ""
                        }
                    }
                }
            }
        }
    }

    FileDialog {
        id: fileDialog

        property string fileType: "video"

        title: KI18n.i18nc("@title:window", "Select file")
        currentFolder: GeneralSettings.fileDialogLastLocation
        fileMode: FileDialog.OpenFile
        nameFilters: {
            if (fileType === "playlist" ) {
                return ["m3u (*.m3u *.m3u8)"]
            } else {
                return [""]
            }
        }

        onAccepted: {
            switch (fileType) {
            case "video":
                root.manager.visiblePlaylist.addItems(fileDialog.selectedFiles, PlaylistModel.Append)
                break
            case "playlist":
                if (fileMode === FileDialog.OpenFile) {
                    root.manager.visiblePlaylist.addItem(fileDialog.selectedFile, PlaylistModel.Append)
                } else {
                    root.manager.visiblePlaylist.saveM3uFile(fileDialog.selectedFile)
                }

                break
            }
            GeneralSettings.fileDialogLastLocation = PathUtils.parentUrl(fileDialog.selectedFile)
            GeneralSettings.save()
        }
        onRejected: root.m_mpv.focus = true
        onVisibleChanged: {
            FlownexPlayerApp.actionsEnabled = !visible
        }
    }

    Component {
        id: folderDialogComponent

        FolderDialog {
            id: folderDialog

            currentFolder: GeneralSettings.fileDialogLastLocation
            onRejected: {
                root.m_mpv.focus = true
                destroy()
            }
            onAccepted: {
                root.manager.visiblePlaylist.addFilesAndFolders([folderDialog.selectedFolder], PlaylistModel.Append)
                GeneralSettings.fileDialogLastLocation = PathUtils.parentUrl(folderDialog.selectedFolder)
                GeneralSettings.save()
                destroy()
            }
        }
    }
}
