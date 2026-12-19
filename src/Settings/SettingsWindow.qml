/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.flownexplayer

Loader {
    id: root

    required property MpvVideo m_mpv

    property int activePage: SettingsWindow.Page.General

    enum Page {
        General = 0,
        Osd,
        Playback,
        Video,
        Audio,
        Subtitles,
        Playlist,
        Mouse,
        Shortcuts,
        CustomCommands,
        Database,
        Debug,
        About,
        None
    }

    function openSettingPage(page: int) : void {
        if (!root.active) {
            root.active = true
            root.loaded.connect(function() {
                root.openSettingPage(page)
            })
            return
        }

        const settingsWindow = root.item as Kirigami.ApplicationWindow
        if (page !== SettingsWindow.Page.None) {
            root.activePage = page
        }
        if (settingsWindow.visible) {
            settingsWindow.raise()
        } else {
            settingsWindow.visible = true
        }
    }

    active: false
    asynchronous: true
    sourceComponent: Kirigami.ApplicationWindow {
        id: settingsWindow

        property string settingsPath: "qrc:/qt/qml/org/kde/flownexplayer/settings"

        width: 860
        height: 620
        minimumWidth: 720
        minimumHeight: 420
        title: KI18n.i18nc("@title:window", "Settings")
        color: ThemeResolver.gray900
        transientParent: null
        pageStack.initialPage: Kirigami.ScrollablePage {
            globalToolBarStyle: Kirigami.ApplicationHeaderStyle.None
            bottomPadding: 0
            leftPadding: 0
            rightPadding: 0
            topPadding: 0

            background: Rectangle {
                color: ThemeResolver.gray900
            }

            ListView {
                id: settingsPagesList

                currentIndex: root.activePage

                property list<Kirigami.Action> pages: [
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "General")
                        icon.name: "configure"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.General
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/GeneralPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Osd")
                        icon.name: "dialog-messages"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Osd
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/OsdPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Playback")
                        icon.name: "media-playback-start"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Playback
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/PlaybackPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Video")
                        icon.name: "video-x-generic"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Video
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/VideoPage.qml`,
                                                               {m_mpv: root.m_mpv})
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Audio")
                        icon.name: "player-volume"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Audio
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/AudioPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Subtitles")
                        icon.name: "add-subtitle"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Subtitles
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/SubtitlesPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Playlist")
                        icon.name: "view-media-playlist"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Playlist
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/PlaylistPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Mouse")
                        icon.name: "input-mouse"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Mouse
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/MousePage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Shortcuts")
                        icon.name: "configure-shortcuts"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Shortcuts
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/ShortcutsPage.qml`,)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Custom Commands")
                        icon.name: "configure"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.CustomCommands
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/CustomCommandsPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Database")
                        icon.name: "server-database"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Database
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/DatabasePage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "Debug")
                        icon.name: "help-about"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.Debug
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(`${settingsWindow.settingsPath}/DebugPage.qml`)
                        }
                    },
                    Kirigami.Action {
                        text: KI18n.i18nc("@action", "About")
                        icon.name: "help-about"
                        onTriggered: {
                            root.activePage = SettingsWindow.Page.About
                            settingsWindow.pageStack.removePage(1)
                            settingsWindow.pageStack.push(aboutPage)
                        }
                    }
                ]

                anchors.fill: parent
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                spacing: 1
                model: pages
                delegate: ItemDelegate {
                    id: delegate

                    required property int index
                    required property Action modelData

                    width: settingsPagesList.width
                    action: delegate.modelData
                    highlighted: delegate.index === ListView.view.currentIndex
                    implicitHeight: 30
                    hoverEnabled: true
                    leftPadding: 14
                    rightPadding: 10
                    background: Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        radius: FlownexPlayerTheme.smallRadius
                        color: delegate.highlighted
                               ? FlownexPlayerTheme.accent
                               : (delegate.hovered ? FlownexPlayerTheme.gray800 : "transparent")

                        Rectangle {
                            visible: delegate.highlighted
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 2
                            height: parent.height - 10
                            radius: 1
                            color: delegate.highlighted ? FlownexPlayerTheme.black : FlownexPlayerTheme.accent
                        }
                    }

                    contentItem: RowLayout {
                        spacing: 9

                        Kirigami.Icon {
                            source: delegate.action.icon.name
                            implicitWidth: 16
                            implicitHeight: 16
                            color: delegate.highlighted ? FlownexPlayerTheme.black : FlownexPlayerTheme.muted
                        }

                        Label {
                            text: delegate.action.text
                            color: delegate.highlighted ? FlownexPlayerTheme.black : FlownexPlayerTheme.white
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                onCurrentIndexChanged: {
                    settingsPagesList.pages[root.activePage].trigger()
                }
            }

            Component {
                id: aboutPage

                Kirigami.AboutPage {
                    aboutData: FlownexPlayerApp.aboutData()
                }
            }
        }

        onClosing: root.active = false

        Component.onCompleted: {
            FlownexPlayerApp.setupEventFilter(settingsWindow)
            pageStack.columnView.columnWidth = 190
        }

        Shortcut {
            sequence: "Esc"
            enabled: FlownexPlayerApp.actionsEnabled
            onActivated: settingsWindow.close()
        }
    }
}
