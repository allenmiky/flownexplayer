/*
 * SPDX-FileCopyrightText: 2021 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer

Kirigami.ScrollablePage {
    id: root

    signal save()

    globalToolBarStyle: Kirigami.ApplicationHeaderStyle.None
    leftPadding: 16
    rightPadding: 16
    topPadding: 8
    bottomPadding: 8

    background: Rectangle {
        color: FlownexPlayerTheme.gray900
    }

    Component.onDestruction: save()
}
