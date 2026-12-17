/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer

CheckBox {
    id: root

    spacing: 6
    padding: 0
    hoverEnabled: true
    font.pixelSize: 12

    indicator: Rectangle {
        implicitWidth: 14
        implicitHeight: 14
        x: root.leftPadding
        y: Math.round((root.height - height) / 2)
        radius: 2
        color: root.down
               ? ThemeResolver.surfacePressed
               : (root.hovered ? "#333333" : ThemeResolver.checkboxFill)
        border.width: 1
        border.color: root.hovered ? ThemeResolver.accent : ThemeResolver.checkboxBorder

        Text {
            visible: root.checked
            anchors.centerIn: parent
            text: "\u2713"
            color: ThemeResolver.white
            font.pixelSize: 11
            font.bold: true
        }
    }

    contentItem: Text {
        leftPadding: root.indicator.width + root.spacing
        text: root.text
        font: root.font
        color: !root.enabled
               ? ThemeResolver.textDisabled
               : (root.hovered ? ThemeResolver.white : ThemeResolver.textSecondary)
        verticalAlignment: Text.AlignVCenter
    }
}
