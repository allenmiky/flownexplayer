/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import Qt.labs.platform as Labs

import org.kde.ki18n

import org.kde.flownexplayer

Labs.Menu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Help")

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.aboutFlownexPlayerAction.icon.name
        text: FlownexPlayerApp.actions.aboutFlownexPlayerAction.text
        onTriggered: FlownexPlayerApp.actions.aboutFlownexPlayerAction.trigger()
    }
    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.reportBugAction.icon.name
        text: FlownexPlayerApp.actions.reportBugAction.text
        onTriggered: FlownexPlayerApp.actions.reportBugAction.trigger()
    }
    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.sponsorAction.icon.name
        text: FlownexPlayerApp.actions.sponsorAction.text
        onTriggered: FlownexPlayerApp.actions.sponsorAction.trigger()
    }
}
