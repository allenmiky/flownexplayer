/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Window

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.config as KConfig

import org.kde.flownexplayer
import org.kde.flownexplayer.playlist
import org.kde.flownexplayer.transcript
import org.kde.flownexplayer.utilities
import org.kde.flownexplayer.settings
import org.kde.flownexplayer.youtube

ApplicationWindow {
    id: appWindow

    property bool containsMouse: false
    property int previousVisibility: Window.Windowed
    property bool wasFullScreen: false
    property bool windowReady: false
    property bool playlistOpenBeforeFullscreen: false
    property bool suppressPlaylistWindowResize: false
    property real playlistExpandedWidth: 0
    property Kirigami.InlineMessage errorBox: null
    property var acceptedSubtitleTypes: ["application/x-subrip", "text/x-ssa", "text/x-microdvd"]
    readonly property bool compactTheme: GeneralSettings.compactFlatTheme
    readonly property bool overlayVideo: appWindow.isFullScreen() || (PlaylistSettings.overlayVideo && !GeneralSettings.compactFlatTheme)
    readonly property alias headerBar: headerItem

    function expandWindowForPlaylist() : void {
        if (appWindow.isFullScreen() || appWindow.isMaximized() || appWindow.playlistExpandedWidth > 0) {
            return
        }
        const dockGap = 2
        const targetExpand = playlist.customWidth * playlist.fsScale + dockGap
        const maxAvail = Screen.desktopAvailableWidth > 0
                         ? Screen.desktopAvailableWidth
                         : (appWindow.width + targetExpand)
        const actualExpand = Math.max(0, Math.min(targetExpand, maxAvail - appWindow.width))
        if (actualExpand > 0) {
            appWindow.playlistExpandedWidth = actualExpand
            appWindow.width += actualExpand
        }
    }

    function restoreWindowFromPlaylist() : void {
        if (appWindow.playlistExpandedWidth <= 0) {
            return
        }
        if (!appWindow.isFullScreen() && !appWindow.isMaximized()) {
            appWindow.width = Math.max(appWindow.minimumWidth, appWindow.width - appWindow.playlistExpandedWidth)
        }
        appWindow.playlistExpandedWidth = 0
    }

    function initPlaylist() : void {
        if (!playlist.isReady || !mpv.isReady) {
            return
        }
        playlist.manager.initialize(CommandLineOptions.startupUrls)
        if (CommandLineOptions.startupUrls.length > 0) {
            Models.recentFilesModel.addRecentFile(CommandLineOptions.startupUrls[0], RecentFilesModel.OpenedFrom.ExternalApp)
        }
    }

    function openFile(path: string, openedFrom: int) : void {
        mpv.stop()
        Models.recentFilesModel.addRecentFile(path, openedFrom)
        playlist.manager.defaultPlaylist.addItem(path, PlaylistModel.Clear)
    }

    function isFullScreen() : bool {
        return appWindow.visibility === Window.FullScreen
    }

    function isMaximized() : bool {
        return appWindow.visibility === Window.Maximized
    }

    function toggleFullScreen() : void {
        if (!isFullScreen()) {
            appWindow.showFullScreen()
        } else {
            exitFullscreen()
        }
    }

    function applyTheme() : void {
        FlownexPlayerApp.activateColorScheme(GeneralSettings.compactFlatTheme
                                      ? ThemeResolver.colorSchemeName
                                      : GeneralSettings.colorScheme)
    }

    function exitFullscreen() : void {
        if (appWindow.previousVisibility === Window.Maximized) {
            appWindow.show()
            appWindow.showMaximized()
        } else {
            appWindow.showNormal()
        }
    }

    function resizeWindow() : void {
        if (SystemUtils.isPlatformWayland() || !GeneralSettings.resizeWindowToVideo || isFullScreen()) {
            return
        }

        appWindow.width = mpv.videoWidth
        appWindow.height = mpv.videoHeight
                + (footerItem.isFloating ? 0 : footerItem.height)
                + (headerItem.visible ? headerItem.height : 0)
                + (menuBar.visible ? menuBar.height : 0)
    }

    objectName: "FlownexPlayerMainWindow"

    visible: true
    title: mpv.mediaTitle || KI18n.i18nc("@title:window", "Flownex Player")
    flags: Qt.Window | (GeneralSettings.compactFlatTheme ? Qt.FramelessWindowHint : 0)
    width: GeneralSettings.compactFlatTheme ? 420 : 1000
    height: GeneralSettings.compactFlatTheme ? 350 : 600
    minimumWidth: GeneralSettings.compactFlatTheme ? ThemeResolver.minWindowWidth : 400
    minimumHeight: GeneralSettings.compactFlatTheme ? 350 : 200
    color: GeneralSettings.compactFlatTheme ? ThemeResolver.black : Kirigami.Theme.backgroundColor

    Component.onCompleted: {
        FlownexPlayerApp.setupEventFilter(appWindow)
        appWindow.applyTheme()

        const hasCommandLineFile = FlownexPlayerApp.url(0).toString() !== ""
        const hasLastPlayedFile = GeneralSettings.lastPlayedFile !== ""
        const hasFileToOpen = hasCommandLineFile || (PlaybackSettings.openLastPlayedFile && hasLastPlayedFile)
        if (GeneralSettings.fullscreenOnStartUp && hasFileToOpen) {
            toggleFullScreen()
        }
        appWindow.windowReady = true
        if (playlist.state === "visible" && !appWindow.isFullScreen()) {
            appWindow.expandWindowForPlaylist()
        }
    }

    onVisibilityChanged: function(visibility) {
        if (visibility === Window.FullScreen) {
            if (!appWindow.wasFullScreen) {
                appWindow.wasFullScreen = true
                appWindow.playlistOpenBeforeFullscreen = (playlist.state === "visible")
                appWindow.suppressPlaylistWindowResize = true
                playlist.state = "hidden"
                appWindow.suppressPlaylistWindowResize = false
            }
        } else if (appWindow.wasFullScreen) {
            appWindow.wasFullScreen = false
            fullscreenPlaylistHideTimer.stop()
            appWindow.suppressPlaylistWindowResize = true
            playlist.state = appWindow.playlistOpenBeforeFullscreen ? "visible" : "hidden"
            appWindow.suppressPlaylistWindowResize = false
            appWindow.playlistOpenBeforeFullscreen = false
            if (playlist.state === "visible") {
                appWindow.expandWindowForPlaylist()
            } else {
                appWindow.restoreWindowFromPlaylist()
            }
        }

        if (PlaybackSettings.pauseWhileMinimized) {
            if (visibility === Window.Minimized) {
                if (mpv.pause) {
                    mpv.preMinimizePlaybackState = MpvVideo.PlaybackState.Paused
                } else {
                    mpv.preMinimizePlaybackState = MpvVideo.PlaybackState.Playing
                }
                mpv.pause = true
            }
            if (previousVisibility === Window.Minimized
                    && visibility === Window.Windowed | Window.Maximized | Window.FullScreen) {
                if (mpv.preMinimizePlaybackState === MpvVideo.PlaybackState.Playing) {
                    mpv.pause = false
                }
            }
        }

        // used to restore window state, when exiting fullscreen,
        // to the one it had before going fullscreen
        if (visibility !== Window.FullScreen) {
            previousVisibility = visibility
        }
    }

    onClosing: {
        const settingsWindow = settingsLoader.item as Window
        controlPanelLoader.closeWindow()
        const sortConfigWindow = playlist.advancedSortWindow.item as Kirigami.ApplicationWindow
        settingsWindow?.close()
        sortConfigWindow?.close()
    }

    menuBar: MenuBarLoader {
        id: menuBarLoader

        state: !appWindow.isFullScreen() && GeneralSettings.showMenuBar && !GeneralSettings.compactFlatTheme && !GeneralSettings.useSystemTheme
               ? "visible"
               : "hidden"
        m_mpv: mpv
        onVisibleChanged: appWindow.resizeWindow()
    }


    Loader {
        active: false
        sourceComponent: KConfig.WindowStateSaver {
            configGroupName: "MainWindow"
        }
        Component.onCompleted: active = GeneralSettings.rememberWindowGeometry
    }

    MprisItem {
        mpvItem: mpv
        window: appWindow
        activePlaylist: playlist.manager.activePlaylist

        onRaise: { FlownexPlayerApp.raiseWindow() }
        onOpenUri: function(uri) {
            appWindow.openFile(uri, RecentFilesModel.OpenedFrom.ExternalApp)
        }
    }

    Header {
        id: headerItem

        readonly property bool playlistDocked: playlist.state === "visible" && !appWindow.overlayVideo
        readonly property int dockGap: appWindow.compactTheme ? 2 : 0
        readonly property bool dockLeft: !appWindow.compactTheme && headerItem.playlistDocked && playlist.edge === Qt.LeftEdge
        readonly property bool dockRight: !appWindow.compactTheme && headerItem.playlistDocked && playlist.edge === Qt.RightEdge

        z: 10
        m_mpv: mpv
        m_menuBarLoader: menuBarLoader
        playlistOpen: playlist.state === "visible"
        anchors.top: appWindow.contentItem.top
        anchors.left: headerItem.dockLeft ? playlist.right : appWindow.contentItem.left
        anchors.leftMargin: headerItem.dockLeft ? headerItem.dockGap : 0
        anchors.right: headerItem.dockRight ? playlist.left : appWindow.contentItem.right
        anchors.rightMargin: headerItem.dockRight ? headerItem.dockGap : 0
    }

    MpvVideo {
        id: mpv

        playlistsManager: playlist.manager

        readonly property bool playlistDocked: playlist.state === "visible" && !appWindow.overlayVideo
        readonly property int dockGap: appWindow.compactTheme ? 2 : 0
        readonly property bool dockLeft: mpv.playlistDocked && playlist.edge === Qt.LeftEdge
        readonly property bool dockRight: mpv.playlistDocked && playlist.edge === Qt.RightEdge

        anchors.left: playlist.edge === Qt.LeftEdge
                      ? (mpv.dockLeft ? playlist.right : appWindow.contentItem.left)
                      : transcript.right
        anchors.leftMargin: mpv.dockLeft ? mpv.dockGap : 0
        anchors.right: playlist.edge === Qt.RightEdge
                       ? (mpv.dockRight ? playlist.left : appWindow.contentItem.right)
                       : transcript.left
        anchors.rightMargin: mpv.dockRight ? mpv.dockGap : 0
        anchors.top: headerItem.visible ? headerItem.bottom : appWindow.contentItem.top
        anchors.bottom: appWindow.isFullScreen() || footerItem.isFloating || !footerItem.visible
                        ? appWindow.contentItem.bottom
                        : footerItem.top

        onFilesDropped: function(urls, mode) {
            playlist.manager.defaultPlaylist.addFilesAndFolders(urls, mode)
            if (mode === PlaylistModel.Behavior.Clear) {
                Models.recentFilesModel.addRecentFile(playlist.manager.activeItemPath(), RecentFilesModel.OpenedFrom.Playlist)
            }
        }

        onVideoReconfig: {
            if (appWindow.compactTheme
                    && appWindow.width === (420 + appWindow.playlistExpandedWidth) && appWindow.height === 350
                    && mpv.videoWidth > 0 && mpv.videoHeight > 0) {
                appWindow.width = 600 + appWindow.playlistExpandedWidth
                appWindow.height = 400
            }
            appWindow.resizeWindow()
        }

        onEofPlayNext: {
            Models.recentFilesModel.addRecentFile(playlist.manager.activeItemPath(), RecentFilesModel.OpenedFrom.Playlist)
        }

        onIsReadyChanged: {
            osd.active = true
            appWindow.initPlaylist()
        }

        Osd {
            id: osd

            maxWidth: mpv.width
        }
    }

    // extra space outside the playlist so that the playlist is not closed
    // when the mouse leaves it by mistake (dragging items, resizing the playlist)
    Item {
        // when window width is very small, there is only 50 pixels not covered by the playlist
        // in that case the extra space is reduced to 30 to allow the playlist to be closed with the mouse
        width: playlist.width >= Window.window.width - 70 ? 30 : 50
        height: playlist.height
        anchors.right: PlaylistSettings.position === "right" ? playlist.left : undefined
        anchors.left: PlaylistSettings.position === "left" ? playlist.right : undefined
        visible: playlist.visible
        HoverHandler {}
    }

    Transcript {
        id: transcript

        m_mpv: mpv
        height: mpv.height
        mainWindowWidth: appWindow.width
        fsScale: appWindow.isFullScreen() && PlaylistSettings.bigFontFullscreen ? 1.36 : 1
    }

    Playlist {
        id: playlist

        property bool isReady: false

        m_mpv: mpv
        z: appWindow.isFullScreen() ? 25 : 5
        y: (appWindow.compactTheme && headerItem.visible && !appWindow.isFullScreen())
           ? headerItem.height
           : (appWindow.compactTheme ? 0 : mpv.y)
        height: (appWindow.compactTheme && headerItem.visible && !appWindow.isFullScreen())
                ? Math.max(0, appWindow.contentItem.height - headerItem.height)
                : (appWindow.compactTheme ? appWindow.contentItem.height : mpv.height)
        mainWindowWidth: appWindow.width
        fsScale: appWindow.isFullScreen() && PlaylistSettings.bigFontFullscreen ? 1.36 : 1

        onStateChanged: {
            if (appWindow.windowReady && !appWindow.suppressPlaylistWindowResize && !appWindow.isFullScreen()) {
                if (state === "visible") {
                    appWindow.expandWindowForPlaylist()
                } else {
                    appWindow.restoreWindowFromPlaylist()
                }
            }
            if (appWindow.isFullScreen()) {
                if (state === "visible" && !playlist.keepOpen) {
                    fullscreenPlaylistHideTimer.restart()
                } else if (state !== "visible") {
                    fullscreenPlaylistHideTimer.stop()
                }
            }
        }

        onKeepOpenChanged: {
            if (!appWindow.isFullScreen() || state !== "visible") {
                return
            }
            if (keepOpen) {
                fullscreenPlaylistHideTimer.stop()
            } else {
                fullscreenPlaylistHideTimer.restart()
            }
        }

        Component.onCompleted: {
            isReady = true
            appWindow.initPlaylist()
        }
    }

    Timer {
        id: fullscreenPlaylistHideTimer

        interval: 350
        repeat: false
        onTriggered: {
            if (appWindow.isFullScreen()
                    && playlist.state === "visible"
                    && !playlist.keepOpen
                    && !playlistEdgeHover.containsMouse
                    && !playlistEdgeHoverLeft.containsMouse) {
                playlist.state = "hidden"
            }
        }
    }

    // Playlist toggle on hover at window edge (fullscreen overlay in compact theme, or legacy)
    MouseArea {
        id: playlistEdgeHover
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: appWindow.isFullScreen() ? 20 : 50
        z: 500
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        enabled: (appWindow.isFullScreen()
                  || (PlaylistSettings.canToggleWithMouse && !GeneralSettings.compactFlatTheme))
                 && PlaylistSettings.position === "right"
                 && playlist.state !== "visible"
        onEntered: playlist.state = "visible"
        onPositionChanged: playlist.state = "visible"
    }
    MouseArea {
        id: playlistEdgeHoverLeft
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: appWindow.isFullScreen() ? 20 : 50
        z: 500
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        enabled: (appWindow.isFullScreen()
                  || (PlaylistSettings.canToggleWithMouse && !GeneralSettings.compactFlatTheme))
                 && PlaylistSettings.position === "left"
                 && playlist.state !== "visible"
        onEntered: playlist.state = "visible"
        onPositionChanged: playlist.state = "visible"
    }

    Footer {
        id: footerItem

        readonly property bool playlistDocked: playlist.state === "visible" && !appWindow.overlayVideo
        readonly property int dockGap: appWindow.compactTheme ? 2 : 0
        readonly property bool dockLeft: footerItem.playlistDocked && playlist.edge === Qt.LeftEdge
        readonly property bool dockRight: footerItem.playlistDocked && playlist.edge === Qt.RightEdge

        z: 20
        anchors.bottom: appWindow.contentItem.bottom
        anchors.left: footerItem.dockLeft ? playlist.right : appWindow.contentItem.left
        anchors.leftMargin: footerItem.dockLeft ? footerItem.dockGap : 0
        anchors.right: footerItem.dockRight ? playlist.left : appWindow.contentItem.right
        anchors.rightMargin: footerItem.dockRight ? footerItem.dockGap : 0

        m_mpv: mpv
        playlistsManager: playlist.manager
        m_menuBarLoader: menuBarLoader
        m_header: headerItem
        playlistOpen: playlist.state === "visible"
    }

    // Frameless window resize handles along outer edges & corners.
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 5
        z: 1000
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: appWindow.compactTheme && !appWindow.isFullScreen() && !appWindow.isMaximized()
        cursorShape: enabled ? Qt.SizeHorCursor : Qt.ArrowCursor
        onPressed: appWindow.startSystemResize(Qt.LeftEdge)
    }
    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 5
        z: 1000
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: appWindow.compactTheme && !appWindow.isFullScreen() && !appWindow.isMaximized()
        cursorShape: enabled ? Qt.SizeHorCursor : Qt.ArrowCursor
        onPressed: appWindow.startSystemResize(Qt.RightEdge)
    }
    MouseArea {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 5
        z: 1000
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: appWindow.compactTheme && !appWindow.isFullScreen() && !appWindow.isMaximized()
        cursorShape: enabled ? Qt.SizeVerCursor : Qt.ArrowCursor
        onPressed: appWindow.startSystemResize(Qt.BottomEdge)
    }
    MouseArea {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: 10
        height: 10
        z: 1001
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: appWindow.compactTheme && !appWindow.isFullScreen() && !appWindow.isMaximized()
        cursorShape: enabled ? Qt.SizeFDiagCursor : Qt.ArrowCursor
        onPressed: appWindow.startSystemResize(Qt.LeftEdge | Qt.BottomEdge)
    }
    MouseArea {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: 10
        height: 10
        z: 1001
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: appWindow.compactTheme && !appWindow.isFullScreen() && !appWindow.isMaximized()
        cursorShape: enabled ? Qt.SizeBDiagCursor : Qt.ArrowCursor
        onPressed: appWindow.startSystemResize(Qt.RightEdge | Qt.BottomEdge)
    }

    Actions {
        id: actions

        m_mpv: mpv
        playlistsManager: playlist.manager
        m_mpvContextMenuLoader: mpvContextMenuLoader
        m_footer: footerItem
        m_openUrlPopup: openUrlPopup

        onOpenFileDialog: {
            const item = fileDialogComponent.createObject(appWindow)
            const fileDialog = item as FileDialog
            fileDialog.open()
        }
        onOpenFolderDialog: {
            const item = folderDialogComponent.createObject(appWindow)
            const folderDialog = item as FolderDialog
            folderDialog.open()
        }
        onOpenSubtitleDialog: {
            const item = subtitlesFileDialogComponent.createObject(appWindow)
            const subtitlesFileDialog = item as FileDialog
            subtitlesFileDialog.open()
        }
    }

    MpvContextMenu {
        id: mpvContextMenuLoader

        m_mpv: mpv
    }

    SettingsWindow {
        id: settingsLoader

        m_mpv: mpv
    }

    ControlPanelWindow {
        id: controlPanelLoader
        m_mpv: mpv
        parentWindow: appWindow
    }

    YouTube {
        id: youtube
    }

    InputPopup {
        id: openUrlPopup

        x: 10
        y: 10
        width: Math.min(appWindow.width * 0.9, 600)
        lastText: GeneralSettings.lastUrl
        buttonText: KI18n.i18nc("@action:button", "Open")
        warningText: youtube.hasYoutubeDl()
                     ? ""
                     : KI18n.i18nc("@info", "Neither <a href=\"https://github.com/yt-dlp/yt-dlp\">yt-dlp</a> nor <a href=\"https://github.com/ytdl-org/youtube-dl\">youtube-dl</a> was found.")

        onSubmitted: function(url) {
            appWindow.openFile(youtube.normalizeUrl(url), RecentFilesModel.OpenedFrom.OpenAction)

            GeneralSettings.lastUrl = url
            GeneralSettings.save()
        }
    }

    Component {
        id: messageBoxComponent

        Kirigami.InlineMessage {
            id: messageBox

            width: Math.min(Kirigami.Units.gridUnit * 50, appWindow.width * 0.8)
            anchors.centerIn: parent

            type: Kirigami.MessageType.Error
            showCloseButton: true

            onVisibleChanged: {
                if (!visible) {
                    destroy()
                }
            }
        }
    }

    Component {
        id: fileDialogComponent

        FileDialog {
            title: KI18n.i18nc("@title:window", "Select File")
            currentFolder: GeneralSettings.fileDialogLastLocation
            fileMode: FileDialog.OpenFile

            onAccepted: {
                appWindow.openFile(selectedFile, RecentFilesModel.OpenedFrom.OpenAction)
                mpv.focus = true

                GeneralSettings.fileDialogLastLocation = PathUtils.parentUrl(selectedFile)
                GeneralSettings.save()
                destroy()
            }
            onRejected: {
                mpv.focus = true
                destroy()
            }
            onVisibleChanged: {
                FlownexPlayerApp.actionsEnabled = !visible
            }
        }
    }

    Component {
        id: subtitlesFileDialogComponent

        FileDialog {
            title: KI18n.i18nc("@title:window", "Select Subtitles File")
            currentFolder: PathUtils.parentUrl(mpv.currentUrl)
            fileMode: FileDialog.OpenFile
            nameFilters: ["Subtitles (*.srt *.ssa *.ass *.sub)"]

            onAccepted: {
                if (appWindow.acceptedSubtitleTypes.includes(MiscUtils.mimeType(selectedFile))) {
                    mpv.addSubtitles(selectedFile)
                }
                destroy()
            }
            onRejected: {
                mpv.focus = true
                destroy()
            }
            onVisibleChanged: {
                FlownexPlayerApp.actionsEnabled = !visible
            }
        }
    }

    Component {
        id: folderDialogComponent

        FolderDialog {
            currentFolder: GeneralSettings.fileDialogLastLocation
            onAccepted: {
                playlist.manager.visiblePlaylist.addFilesAndFolders([selectedFolder], PlaylistModel.Clear)
                GeneralSettings.fileDialogLastLocation = PathUtils.parentUrl(selectedFolder)
                GeneralSettings.save()
                destroy()
            }
            onRejected: {
                mpv.focus = true
                destroy()
            }
            onVisibleChanged: {
                FlownexPlayerApp.actionsEnabled = !visible
            }
        }
    }

    Connections {
        target: actions
        function onTogglePlaylist() {
            if (playlist.state === "visible") {
                playlist.state = "hidden"
            } else {
                playlist.state = "visible"
            }
        }
        function onToggleControlPanel() {
            controlPanelLoader.toggle()
        }
        function onToggleTranscript() {
            transcript.toggle()
        }
        function onOpenSettingsWindow(page) {
            settingsLoader.openSettingPage(page)
        }
    }

    Connections {
        target: mpv
        function onOpenPlaylist() {
            playlist.state = "visible"
        }
        function onClosePlaylist() {
            playlist.state = "hidden"
        }
    }

    Connections {
        id: miscUtilsOnErrorConnection
        target: MiscUtils
        function onError(message) {
            if (appWindow.errorBox === null) {
                appWindow.errorBox = messageBoxComponent.createObject(appWindow)
            }
            appWindow.errorBox.visible = true
            appWindow.errorBox.text = message
        }
    }

    Connections {
        target: OsdUtils
        function onMessageReceived(message, context) {
            osd.message(message)
        }
    }

    Connections {
        target: Models.customCommandsModel
        function onRunCommandRequested(command) {
            mpv.userCommand(command)
        }
    }

    Connections {
        target: FlownexPlayerApp
        function onQmlApplicationMouseLeave() {
            if (appWindow.isFullScreen()) {
                if (!playlist.keepOpen) {
                    playlist.state = "hidden"
                }
            } else if (PlaylistSettings.canToggleWithMouse && !GeneralSettings.compactFlatTheme && appWindow.isMaximized()) {
                playlist.state = "hidden"
            }
            appWindow.containsMouse = false
        }
        function onQmlApplicationMouseEnter() {
            appWindow.containsMouse = true
        }
        function onOpenUrl(url) {
            if (GeneralSettings.appendVideoToSingleInstance) {
                let behavior = GeneralSettings.playNewFileInSingleInstance
                    ? PlaylistModel.AppendAndPlay
                    : PlaylistModel.Append

                playlist.manager.defaultPlaylist.addItem(url.toString(), behavior)
                return
            }

            appWindow.openFile(url, RecentFilesModel.OpenedFrom.ExternalApp)
        }
        function onOpenRecentFile(url) {
            appWindow.openFile(url, RecentFilesModel.OpenedFrom.Other)
        }
    }

    Connections {
        target: GeneralSettings
        function onMaxRecentFilesChanged() {
            Models.recentFilesModel.getItems()
        }
        function onResizeWindowToVideoChanged() {
            appWindow.resizeWindow()
        }
        function onColorSchemeChanged() {
            appWindow.applyTheme()
        }
        function onCompactFlatThemeChanged() {
            appWindow.applyTheme()
        }
    }
    Connections {
        target: OsdSettings
        function onOsdFontSizeChanged() {
            OsdUtils.message("Test osd font size", OsdUtils.Context.None)
        }
    }
    Connections {
        target: AudioSettings
        function onPreferredTrackChanged() {
            mpv.audioId = AudioSettings.preferredTrack
        }
        function onPreferredLanguageChanged() {
            mpv.setProperty(MpvProperties.AudioLanguage, AudioSettings.preferredLanguage.replace(/\s+/g, ''))
        }
        function onReplayGainChanged() {
            mpv.setProperty(MpvProperties.ReplayGain, AudioSettings.replayGain)
        }
        function onReplayGainPreampChanged() {
            mpv.setProperty(MpvProperties.ReplayGainPreamp, AudioSettings.replayGainPreamp)
        }
        function onReplayGainPreventClipChanged() {
            mpv.setProperty(MpvProperties.ReplayGainClip, !AudioSettings.replayGainPreventClip)
        }
        function onReplayGainFallbackChanged() {
            mpv.setProperty(MpvProperties.ReplayGainFallback, AudioSettings.replayGainFallback)
        }
    }
    Connections {
        target: PlaybackSettings
        function onYtdlFormatChanged() {
            mpv.setProperty(MpvProperties.YtdlFormat, PlaybackSettings.ytdlFormat)
        }
        function onHWDecodingChanged() {
            mpv.setProperty(MpvProperties.HardwareDecoding, PlaybackSettings.hWDecoding)
        }
    }
    Connections {
        target: SubtitlesSettings
        function onAutoSelectSubtitlesChanged() {
            mpv.selectSubtitleTrack()
        }
        function onPreferredLanguageChanged() {
            mpv.setProperty(MpvProperties.SubtitleLanguage, SubtitlesSettings.preferredLanguage.replace(/\s+/g, ''))
        }
        function onPreferredTrackChanged() {
            mpv.subtitleId = SubtitlesSettings.preferredTrack
        }
        function onAllowOnBlackBordersChanged() {
            mpv.setProperty(MpvProperties.SubtitleUseMargins, SubtitlesSettings.allowOnBlackBorders ? "yes" : "no")
            mpv.setProperty(MpvProperties.SubtitleAssForceMargins, SubtitlesSettings.allowOnBlackBorders ? "yes" : "no")
        }
        function onFontFamilyChanged() {
            mpv.setProperty(MpvProperties.SubtitleFont, SubtitlesSettings.fontFamily)
        }
        function onFontSizeChanged() {
            mpv.setProperty(MpvProperties.SubtitleFontSize, SubtitlesSettings.fontSize)
        }
        function onIsBoldChanged() {
            mpv.setProperty(MpvProperties.SubtitleBold, SubtitlesSettings.isBold)
        }
        function onIsItalicChanged() {
            mpv.setProperty(MpvProperties.SubtitleItalic, SubtitlesSettings.isItalic)
        }
        function onFontColorChanged() {
            mpv.setProperty(MpvProperties.SubtitleColor, SubtitlesSettings.fontColor)
        }
        function onShadowColorChanged() {
            mpv.setProperty(MpvProperties.SubtitleShadowColor, SubtitlesSettings.shadowColor)
        }
        function onShadowOffsetChanged() {
            mpv.setProperty(MpvProperties.SubtitleShadowOffset, SubtitlesSettings.shadowOffset)
        }
        function onBorderColorChanged() {
            mpv.setProperty(MpvProperties.SubtitleBorderColor, SubtitlesSettings.borderColor)
        }
        function onBorderSizeChanged() {
            mpv.setProperty(MpvProperties.SubtitleBorderSize, SubtitlesSettings.borderSize)
        }
        function onBorderStyleChanged() {
            mpv.setProperty(MpvProperties.SubtitleBorderStyle, SubtitlesSettings.borderStyle)
        }
    }
    Connections {
        target: VideoSettings
        function onScreenshotTemplateChanged() {
            mpv.setProperty(MpvProperties.ScreenshotTemplate, VideoSettings.screenshotTemplate)
        }
        function onScreenshotFormatChanged() {
            mpv.setProperty(MpvProperties.ScreenshotFormat, VideoSettings.screenshotFormat)
        }
    }
}
