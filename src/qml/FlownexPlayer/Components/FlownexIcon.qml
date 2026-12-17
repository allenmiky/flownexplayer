/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import Qt5Compat.GraphicalEffects

import org.kde.flownexplayer

// Renders one of Flownex Player's monochrome SVG assets tinted to an arbitrary color.
Item {
    id: root

    property url source
    property color color: ThemeResolver.white
    property real sourceWidth: 0
    property real sourceHeight: 0
    property bool smooth: true

    implicitWidth: sourceWidth
    implicitHeight: sourceHeight

    Image {
        id: image

        anchors.fill: parent
        source: root.source
        sourceSize.width: Math.max(1, Math.round(root.width))
        sourceSize.height: Math.max(1, Math.round(root.height))
        fillMode: Image.PreserveAspectFit
        smooth: root.smooth
        visible: false
    }

    ColorOverlay {
        anchors.fill: image
        source: image
        color: root.color
    }
}
