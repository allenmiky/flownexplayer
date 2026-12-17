/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer

Button {
    id: root

    implicitHeight: 20
    leftPadding: 8
    rightPadding: 8
    topPadding: 0
    bottomPadding: 0
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    font.pixelSize: 11

    contentItem: Text {
        text: root.text
        font: root.font
        color: !root.enabled
               ? ThemeResolver.textDisabled
               : (root.hovered || root.down ? ThemeResolver.white : ThemeResolver.textSecondary)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: ThemeResolver.smallRadius
        color: !root.enabled
               ? "#2B2B2B"
               : (root.down
                  ? ThemeResolver.buttonPressed
                  : (root.hovered ? ThemeResolver.buttonHover : ThemeResolver.buttonSurface))
        border.width: 1
        border.color: root.hovered && root.enabled
                      ? ThemeResolver.black600
                      : ThemeResolver.buttonBorder
    }
}
