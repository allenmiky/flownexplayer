/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer
import org.kde.flownexplayer.settings

FlatMenu {
    id: root

    title: KI18n.i18nc("@title:menu", "&File")

    FlatMenuItem { action: FlownexPlayerApp.actions.openFileAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.openFolderAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.openUrlAction }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.loadLastPlayedFileAction
        enabled: GeneralSettings.lastPlayedFile !== ""
    }

    FlatMenu {
        id: recentFilesMenu

        title: KI18n.i18nc("@title:menu", "Recent Files")
        onAboutToShow: instantiator.model = Models.recentFilesModel

        Instantiator {
            id: instantiator

            model: 0
            delegate: FlatMenuItem {
                id: delegate

                required property string url
                required property string toolTipText
                required property string filename
                required property int openedFrom

                text: openedFrom === RecentFilesModel.OpenedFrom.OpenAction
                      || openedFrom === RecentFilesModel.OpenedFrom.ExternalApp
                      ? `<strong>${delegate.filename}</strong>`
                      : delegate.filename

                onClicked: {
                    recentFilesMenu.dismiss()
                    FlownexPlayerApp.openRecentFile(delegate.url)
                }

                ToolTip {
                    text: delegate.toolTipText
                }
            }
            onObjectAdded: (index, object) => recentFilesMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => recentFilesMenu.removeItem(object)
        }

        FlatMenuSeparator {}
        FlatMenuItem {
            text: KI18n.i18nc("@action:inmenu", "Clear List")
            onClicked: Models.recentFilesModel.deleteEntries()
        }
    }


    FlatMenuSeparator {}

    FlatMenuItem { action: FlownexPlayerApp.actions.quitApplicationAction }
}
