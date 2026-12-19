/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer
import org.kde.flownexplayer.settings

PlaylistItemDelegate {
    id: root

    property real dragHandleWidth: 16

    implicitHeight: 20

    contentItem: Item {
        width: root.width
        height: root.height

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // Drag handle appears only while hovering, keeping the row clean.
            Item {
                clip: true
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredHeight: root.height
                Layout.preferredWidth: root.hovered ? root.dragHandleWidth : 0

                Behavior on Layout.preferredWidth {
                    NumberAnimation {
                        duration: Kirigami.Units.shortDuration
                        easing.type: Easing.OutCubic
                    }
                }

                Kirigami.ListItemDragHandle {
                    id: dragHandle

                    listItem: root.dragRect
                    listView: root.ListView?.view
                    width: root.dragHandleWidth
                    anchors.verticalCenter: parent.verticalCenter

                    onMoveRequested: function (oldIndex, newIndex) {
                        root.selectItem(oldIndex, PlaylistFilterProxyModel.Single)
                        root.moveItems(oldIndex, newIndex)
                    }

                    onDragActiveChanged: {
                        root.cacheItem()
                    }
                }
            }

            Item { Layout.preferredWidth: 5; Layout.fillHeight: true }

            Kirigami.Icon {
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: 15
                Layout.preferredHeight: 15
                source: root.fileType === "audio" ? "audio-x-generic" : "video-x-generic"
                color: root.getIconColor()
            }

            Item { Layout.preferredWidth: 5; Layout.fillHeight: true }

            LabelWithTooltip {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: root.getLabelColor()
                horizontalAlignment: Qt.AlignLeft
                verticalAlignment: Qt.AlignVCenter
                elide: Text.ElideRight
                font.pixelSize: root.getFontSize()
                text: (root.index + 1) + ". "
                      + (PlaylistSettings.showMediaTitle ? root.titleWithFallback : root.nameWithFallbackRole)
            }

            Label {
                visible: root.formattedDuration.length > 0
                text: root.formattedDuration
                color: root.getLabelColor()
                font.pixelSize: 11
                leftPadding: 8
                rightPadding: 8
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    visible: PlaybackSettings.restoreFilePosition
                    anchors.right: parent.right
                    anchors.top: parent.bottom
                    height: 2
                    width: parent.width
                    color: ThemeResolver.black

                    Rectangle {
                        height: 2
                        width: root.isPlaying
                               ? root.m_mpv.position / root.m_mpv.duration * parent.width
                               : root.playbackPosition * parent.width
                        color: ThemeResolver.accent
                    }
                }
            }

            Item { Layout.preferredWidth: 5; Layout.fillHeight: true }
        }
    }
}
