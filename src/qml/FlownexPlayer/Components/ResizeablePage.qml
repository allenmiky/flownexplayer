/*
 * SPDX-FileCopyrightText: 2026 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 Muhammet Sadık Uğursoy <sadikugursoy@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer
import org.kde.flownexplayer.settings

Page {
    id: root

    required property real fsScale
    required property int mainWindowWidth

    property bool isSmallWindowSize: mainWindowWidth < 600
    property int buttonSize: Kirigami.Units.iconSizes.small
    property int edge: Qt.RightEdge
    property real customWidth: 260

    property alias pageContent: pageContent.data

    readonly property alias pageEdgeBorder: pageEdgeBorder
    readonly property bool borderHovered: resizeHandlerTall.hovered
                                          || resizeHandlerCentral.hovered
                                          || resizeHandlerTall.pressed
                                          || resizeHandlerCentral.pressed

    signal saveWidth()
    signal resize(int delta)

    x: root.edge === Qt.RightEdge ? root.mainWindowWidth : -root.width
    y: 0
    padding: 0
    state: "hidden"
    width: customWidth

    Rectangle {
        anchors.fill: parent
        color: ThemeResolver.gray800

        // Playlist and Transcript override this Item
        Item {
            id: pageContent
            anchors.fill: parent
        }

        Rectangle {
            id: pageEdgeBorder

            x: GeneralSettings.compactFlatTheme
               ? (root.edge === Qt.RightEdge ? -width : parent.width)
               : (root.edge === Qt.RightEdge ? 0 : parent.width - width)
            y: GeneralSettings.compactFlatTheme ? 0 : -root.implicitHeaderHeight
            width: 2
            height: root.height
            color: ThemeResolver.black

            z: 50

            ResizeHandler {
                id: resizeHandlerTall

                anchors.horizontalCenter: parent.horizontalCenter
                width: 8
                height: parent.height

                onPositionChanged: function (pX) {
                    root.resize(pX)
                }

                onReleased: {
                    root.saveWidth()
                }
            }

            Rectangle {
                id: dragHandle

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: 40
                color: (resizeHandlerTall.hovered || resizeHandlerCentral.hovered)
                       ? ThemeResolver.accent
                       : "transparent"
                radius: ThemeResolver.smallRadius

                ResizeHandler {
                    id: resizeHandlerCentral

                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 18
                    height: parent.height

                    onPositionChanged: function (pX) {
                        root.resize(pX)
                    }

                    onReleased: {
                        root.saveWidth()
                    }
                }
            }
        }
    }

    states: [
        State {
            name: "hidden"

            PropertyChanges {
                root.x: root.edge === Qt.RightEdge
                        ? root.mainWindowWidth
                        : -width
                root.visible: false
            }
        },
        State {
            name : "visible"

            PropertyChanges {
                root.x: root.edge === Qt.RightEdge
                        ? (GeneralSettings.compactFlatTheme
                           ? root.mainWindowWidth - root.width
                           : root.mainWindowWidth - root.width + 1)
                        : 0
                root.visible: true
            }
        }
    ]

    transitions: [
        Transition {
            from: "visible"
            to: "hidden"

            SequentialAnimation {
                NumberAnimation {
                    target: root
                    property: "x"
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.InQuad
                }

                PropertyAction {
                    target: root
                    property: "visible"
                    value: false
                }
            }
        },
        Transition {
            from: "hidden"
            to: "visible"

            SequentialAnimation {
                PropertyAction {
                    target: root
                    property: "visible"
                    value: true
                }

                NumberAnimation {
                    target: root
                    property: "x"
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.OutQuad
                }
            }
        }
    ]
}
