/*
 * SPDX-FileCopyrightText: 2023 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.flownexplayer
import org.kde.flownexplayer.settings

Slider {
    id: root

    required property MpvItem m_mpv

    property alias label: volumeLabel

    from: 0
    to: root.m_mpv.volumeMax
    value: root.m_mpv.volume
    implicitWidth: 63
    implicitHeight: 16
    wheelEnabled: true
    stepSize: AudioSettings.volumeStep
    leftPadding: 0
    rightPadding: 0

    handle: Item { visible: false }

    background: Item {
        scale: root.mirrored ? -1 : 1

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 2
            color: ThemeResolver.black
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, Math.min(1, root.position)) * parent.width
            height: 2
            color: ThemeResolver.accent
        }

        Rectangle {
            x: Math.max(0, Math.min(1, root.position)) * (parent.width - width)
            anchors.verticalCenter: parent.verticalCenter
            width: 6
            height: 6
            radius: width / 2
            color: ThemeResolver.white
        }
    }

    onPressedChanged: {
        if (!root.pressed) {
            root.m_mpv.volume = Math.round(value)
        }
    }

    onValueChanged: {
        if (!root.m_mpv.isReady) {
            return
        }
        if (Math.round(root.value) !== root.m_mpv.volume) {
            root.m_mpv.volume = Math.round(root.value)
        }
    }

    // Kept for API compatibility with FlownexPlayer's existing volume overlay.
    Label {
        id: volumeLabel

        visible: false
        text: Math.round(root.value)
        color: ThemeResolver.white
        font.pixelSize: 12
    }
}
