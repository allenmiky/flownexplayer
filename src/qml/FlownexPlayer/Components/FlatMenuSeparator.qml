/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer

MenuSeparator {
    id: root

    implicitHeight: 8
    topPadding: 3
    bottomPadding: 3
    leftPadding: 0
    rightPadding: 0

    contentItem: Item {

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: ThemeResolver.menuSeparatorDark
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 1
            height: 1
            color: ThemeResolver.menuSeparatorLight
        }
    }

    background: Item {}
}
