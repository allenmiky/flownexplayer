/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer

Menu {
    id: root

    property bool contextMenu: false

    overlap: 1
    topPadding: 3
    bottomPadding: 3
    leftPadding: 2
    rightPadding: 2

    delegate: FlatMenuItem {}

    background: Rectangle {
        color: ThemeResolver.menuBackground
        radius: 0
        border.width: 1
        border.color: ThemeResolver.menuBorderOuter

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: "transparent"
            border.width: 1
            border.color: ThemeResolver.menuBorderInner
        }
    }

    enter: Transition {
        NumberAnimation {
            properties: "scale, opacity"
            from: 0.95
            to: 1.0
            duration: 100
            easing.type: Easing.OutQuad
        }
    }

    exit: Transition {
        NumberAnimation {
            properties: "scale, opacity"
            from: 1.0
            to: 0.95
            duration: 80
            easing.type: Easing.InQuad
        }
    }
}
