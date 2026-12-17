/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer

ToolButton {
    id: root

    property bool accent: false
    property color normalIconColor: ThemeResolver.text
    property color accentColor: ThemeResolver.accent

    implicitWidth: ThemeResolver.controlHeight
    implicitHeight: ThemeResolver.controlHeight
    Layout.alignment: Qt.AlignVCenter
    padding: 0
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    display: AbstractButton.IconOnly
    icon.width: ThemeResolver.iconSize
    icon.height: ThemeResolver.iconSize
    opacity: enabled ? 1.0 : 0.6

    // Breeze's ToolButton paints the icon inside its default background item,
    // so replacing the background requires providing our own icon content item.
    contentItem: Kirigami.Icon {
        implicitWidth: ThemeResolver.iconSize
        implicitHeight: ThemeResolver.iconSize
        source: root.icon.name.length > 0 ? root.icon.name : root.icon.source
        color: !root.enabled
               ? ThemeResolver.textDisabled
               : (root.accent || root.checked ? root.accentColor : root.normalIconColor)
    }

    background: Rectangle {
        radius: ThemeResolver.radius
        color: root.down
               ? ThemeResolver.surfacePressed
               : (root.hovered || root.checked ? ThemeResolver.surfaceHover : "transparent")

        Behavior on color {
            ColorAnimation { duration: 80 }
        }
    }
}
