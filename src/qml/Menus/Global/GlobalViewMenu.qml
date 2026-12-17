/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import Qt.labs.platform as Labs

import org.kde.ki18n

import org.kde.flownexplayer
import org.kde.flownexplayer.settings

Labs.Menu {
    id: root

    title: KI18n.i18nc("@title:menu", "&View")

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.toggleFullscreenAction.icon.name
        text: FlownexPlayerApp.actions.toggleFullscreenAction.text
        onTriggered: FlownexPlayerApp.actions.toggleFullscreenAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.toggleMenuBarAction.icon.name
        text: {
            if (GeneralSettings.showMenuBar) {
                return KI18n.i18nc("@action:inmenu", "Hide Menubar")
            } else {
                return KI18n.i18nc("@action:inmenu", "Show Menubar")
            }
        }
        onTriggered: FlownexPlayerApp.actions.toggleMenuBarAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.toggleHeaderAction.icon.name
        text: {
            if (GeneralSettings.showHeader) {
                return KI18n.i18nc("@action:inmenu", "Hide Toolbar")
            } else {
                return KI18n.i18nc("@action:inmenu", "Show Toolbar")
            }
        }
        onTriggered: FlownexPlayerApp.actions.toggleHeaderAction.trigger()
    }
}
