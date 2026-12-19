/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer

Slider {
    id: root

    property real resetValue: 0
    property color fillColor: "#1E88E5"
    property color trackColor: "#141414"
    property color handleColor: ThemeResolver.white

    signal userAdjusted(real newValue)

    orientation: Qt.Vertical
    implicitWidth: 20
    implicitHeight: 92
    topPadding: 5
    bottomPadding: 5
    leftPadding: 0
    rightPadding: 0
    wheelEnabled: true
    hoverEnabled: true
    focusPolicy: Qt.NoFocus

    background: Item {
        x: Math.round((root.width - width) / 2)
        y: root.topPadding
        width: 2
        height: root.availableHeight

        Rectangle {
            anchors.fill: parent
            color: root.trackColor
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Math.max(0, Math.min(1, root.visualPosition === undefined ? root.position : (1.0 - root.visualPosition))) * parent.height
            color: root.enabled ? root.fillColor : "#4A6075"
        }
    }

    handle: Rectangle {
        x: Math.round((root.width - width) / 2)
        y: root.topPadding + root.visualPosition * (root.availableHeight - height)
        width: 9
        height: 9
        radius: width / 2
        color: root.enabled ? root.handleColor : "#A0A0A0"
        border.width: root.hovered || root.pressed ? 1 : 0
        border.color: "#141414"
    }

    onMoved: root.userAdjusted(root.value)

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton
        onClicked: {
            root.value = root.resetValue
            root.userAdjusted(root.resetValue)
        }
    }
}
