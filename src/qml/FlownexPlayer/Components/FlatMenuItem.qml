/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.flownexplayer

MenuItem {
    id: root

    property bool isRadio: autoExclusive
    readonly property bool isActiveHover: root.enabled && (root.highlighted || root.hovered)
    readonly property string shortcutText: root.action && root.action.shortcut
                                         ? String(root.action.shortcut)
                                         : ""

    implicitWidth: Math.max(230, leftPadding + contentRow.implicitWidth + rightPadding)
    implicitHeight: 24
    topPadding: 3
    bottomPadding: 3
    leftPadding: 28
    rightPadding: 22
    font.pixelSize: 12

    contentItem: RowLayout {
        id: contentRow

        spacing: 16

        Text {
            Layout.fillWidth: true
            text: root.text.replace(/&([^&])/g, "$1").replace(/&&/g, "&")
            font: root.font
            color: !root.enabled
                   ? ThemeResolver.textDisabled
                   : (root.isActiveHover ? ThemeResolver.accent : ThemeResolver.white)
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            visible: root.text.length > 0
        }

        Text {
            visible: !root.subMenu && root.shortcutText.length > 0
            text: root.shortcutText
            font.pixelSize: 11
            color: !root.enabled
                   ? ThemeResolver.textDisabled
                   : (root.isActiveHover ? ThemeResolver.accent : ThemeResolver.textSecondary)
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
        }
    }

    indicator: Item {
        visible: root.checkable && root.checked
        x: 7
        y: Math.round((root.height - height) / 2)
        width: 14
        height: 14

        // Radio indicator (circle with blue center dot)
        Rectangle {
            anchors.fill: parent
            visible: root.isRadio
            radius: width / 2
            color: ThemeResolver.checkboxFill
            border.width: 1
            border.color: ThemeResolver.checkboxBorder

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: width / 2
                color: ThemeResolver.radioBlue
            }
        }

        // Checkbox indicator (dark rounded square with crisp white checkmark)
        Rectangle {
            anchors.fill: parent
            visible: !root.isRadio
            radius: 2
            color: ThemeResolver.checkboxFill
            border.width: 1
            border.color: "#141414"

            Text {
                anchors.centerIn: parent
                text: "\u2713"
                color: ThemeResolver.white
                font.pixelSize: 11
                font.bold: true
            }
        }
    }

    arrow: Text {
        visible: root.subMenu
        x: root.width - width - 8
        y: Math.round((root.height - height) / 2)
        text: "\u203A"
        color: !root.enabled
               ? ThemeResolver.textDisabled
               : (root.isActiveHover ? ThemeResolver.accent : ThemeResolver.textSecondary)
        font.pixelSize: 14
    }

    background: Rectangle {
        anchors.fill: parent
        radius: 0
        color: !root.enabled
               ? "transparent"
               : (root.down
                  ? "#101010"
                  : (root.isActiveHover ? ThemeResolver.menuHoverBackground : "transparent"))
    }
}
