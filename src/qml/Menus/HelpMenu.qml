/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer

FlatMenu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Help")

    FlatMenuItem { action: FlownexPlayerApp.actions.aboutFlownexPlayerAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.reportBugAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.sponsorAction }
}
