/*
 * SPDX-FileCopyrightText: 2022 Kartikey Subramanium <kartikey@tutanota.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.flownexplayer

FlatIconButton {
    id: root

    required property MpvVideo m_mpv
    required property MenuBarLoader m_menuBarLoader

    property int position: HamburgerMenu.Position.Header
    property bool isOpen: false

    enum Position {
        Header = 0,
        Footer
    }

    icon.name: "application-menu"

    onReleased: {
        root.isOpen = !root.isOpen
    }

    Loader {
        id: menuLoader

        asynchronous: true
        active: root.m_menuBarLoader.state === "hidden"
        sourceComponent: FlatMenu {
            id: menu

            parent: root
            y: root.position === HamburgerMenu.Position.Header
               ? root.height + Kirigami.Units.largeSpacing
               : -height - Kirigami.Units.largeSpacing
            visible:  root.isOpen
            closePolicy: Popup.CloseOnReleaseOutside
            onClosed: root.isOpen = menu.visible
            modal: true

            FlatMenuItem {
                action: FlownexPlayerApp.actions.openFileAction
                visible: root.position === HamburgerMenu.Position.Footer
            }
            FlatMenuItem {
                action: FlownexPlayerApp.actions.openFolderAction
            }
            FlatMenuItem {
                action: FlownexPlayerApp.actions.openUrlAction
                visible: root.position === HamburgerMenu.Position.Footer
            }

            FlatMenu {
                title: KI18n.i18nc("@title:menu", "Recent Files")

                Repeater {
                    model: Models.recentFilesModel
                    delegate: FlatMenuItem {
                        id: delegate

                        required property string url
                        required property string filename
                        required property int openedFrom

                        text: openedFrom === RecentFilesModel.OpenedFrom.OpenAction
                              || openedFrom === RecentFilesModel.OpenedFrom.ExternalApp
                              ? `<strong>${delegate.filename}</strong>`
                              : delegate.filename

                        onClicked: {
                            const mainWindow = Window.window as Main
                            mainWindow.openFile(delegate.url, RecentFilesModel.OpenedFrom.Other)
                        }
                    }
                }
            }

            SubtitleTracksMenu {
                id: primarySubtitlesMenu

                m_mpv: root.m_mpv
                isPrimarySubtitleMenu: true
                title: KI18n.i18nc("@title:menu", "Primary Subtitle")
            }

            SubtitleTracksMenu {
                m_mpv: root.m_mpv
                isPrimarySubtitleMenu: false
                title: KI18n.i18nc("@title:menu", "Secondary Subtitle")
            }


            AudioTracksMenu {
                id: audioMenu

                m_mpv: root.m_mpv

                title: KI18n.i18nc("@title:menu", "Audio Track")
                model: m_mpv.audioTracksModel
                enabled: m_mpv.audioTracksModel.rowCount > 0
            }

            FlatMenuSeparator {}

            FlatMenuItem { action: FlownexPlayerApp.actions.toggleFullscreenAction }
            FlatMenuItem { action: FlownexPlayerApp.actions.toggleDeinterlacingAction }
            FlatMenuItem { action: FlownexPlayerApp.actions.screenshotAction }

            FlatMenuSeparator {}

            FlatMenuItem {
                action: FlownexPlayerApp.actions.configureAction
                visible: root.position === HamburgerMenu.Position.Footer
            }
            FlatMenuItem { action: FlownexPlayerApp.actions.configureShortcutsAction }
            FlatMenuItem { action: FlownexPlayerApp.actions.aboutFlownexPlayerAction }

            FlatMenuSeparator {}

            FlatMenu {
                title: KI18n.i18nc("@title:menu", "&More")

                FileMenu {}
                ViewMenu {}
                PlaybackMenu {}
                VideoMenu {}
                SubtitlesMenu {
                    m_mpv: root.m_mpv
                }
                AudioMenu {
                    m_mpv: root.m_mpv
                }
                SettingsMenu {}
                HelpMenu {}
            }
        }
    }

}
