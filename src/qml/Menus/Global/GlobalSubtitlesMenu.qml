/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQml
import QtQuick
import Qt.labs.platform as Labs

import org.kde.ki18n

import org.kde.flownexplayer

Labs.Menu {
    id: root

    required property MpvVideo m_mpv

    title: KI18n.i18nc("@title:menu", "&Subtitles")

    Labs.Menu {
        id: primarySubtitleMenu

        title: KI18n.i18nc("@title:menu", "Primary Subtitle")
        enabled: root.m_mpv.subtitleTracksModel.rowCount > 1

        Instantiator {
            model: root.m_mpv.subtitleTracksModel
            delegate: Labs.MenuItem {
                id: primarySubDelegate

                required property string displayText
                required property string language
                required property string title
                required property string codec
                required property string trackId

                enabled: primarySubDelegate.trackId !== root.m_mpv.secondarySubtitleId || primarySubDelegate.trackId === 0
                checkable: true
                checked: primarySubDelegate.trackId === root.m_mpv.subtitleId
                text: primarySubDelegate.displayText
                onTriggered: {
                    root.m_mpv.subtitleId = primarySubDelegate.trackId === root.m_mpv.subtitleId ? -1 : primarySubDelegate.trackId
                }
            }
            onObjectAdded: function(index, object) {
                primarySubtitleMenu.insertItem(index, object)
            }
            onObjectRemoved: function(index, object) {
                primarySubtitleMenu.removeItem(object)
            }
        }
    }

    Labs.Menu {
        id: secondarySubtitleMenu

        title: KI18n.i18nc("@title:menu", "Secondary Subtitle")
        enabled: root.m_mpv.subtitleTracksModel.rowCount > 1

        Instantiator {
            model: root.m_mpv.subtitleTracksModel
            delegate: Labs.MenuItem {
                id: secondarySubDelegate

                required property string displayText
                required property string language
                required property string title
                required property string codec
                required property string trackId

                enabled: secondarySubDelegate.trackId !== root.m_mpv.subtitleId || secondarySubDelegate.trackId === 0
                checkable: true
                checked: secondarySubDelegate.trackId === root.m_mpv.secondarySubtitleId
                text: secondarySubDelegate.displayText
                onTriggered: {
                    root.m_mpv.secondarySubtitleId = secondarySubDelegate.trackId === root.m_mpv.secondarySubtitleId ? -1 : secondarySubDelegate.trackId
                }
            }
            onObjectAdded: function(index, object) {
                secondarySubtitleMenu.insertItem(index, object)
            }
            onObjectRemoved: function(index, object) {
                secondarySubtitleMenu.removeItem(object)
            }
        }
    }

    Labs.MenuItem {
        text: FlownexPlayerApp.actions.toggleTranscriptAction.text
        enabled: root.m_mpv.playbackState !== MpvItem.PlaybackState.Stopped
        onTriggered: FlownexPlayerApp.actions.toggleTranscriptAction.trigger()
    }

    Labs.MenuSeparator {}

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.addExternalSubtitleAction.icon.name
        text: FlownexPlayerApp.actions.addExternalSubtitleAction.text
        onTriggered: FlownexPlayerApp.actions.addExternalSubtitleAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleIncreaseFontSizeAction.icon.name
        text: FlownexPlayerApp.actions.subtitleIncreaseFontSizeAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleIncreaseFontSizeAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleDecreaseFontSizeAction.icon.name
        text: FlownexPlayerApp.actions.subtitleDecreaseFontSizeAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleDecreaseFontSizeAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleMoveUpAction.icon.name
        text: FlownexPlayerApp.actions.subtitleMoveUpAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleMoveUpAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleMoveDownAction.icon.name
        text: FlownexPlayerApp.actions.subtitleMoveDownAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleMoveDownAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleQuickenAction.icon.name
        text: FlownexPlayerApp.actions.subtitleQuickenAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleQuickenAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleDelayAction.icon.name
        text: FlownexPlayerApp.actions.subtitleDelayAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleDelayAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleToggleAction.icon.name
        text: FlownexPlayerApp.actions.subtitleToggleAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleToggleAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleCycleUpAction.icon.name
        text: FlownexPlayerApp.actions.subtitleCycleUpAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleCycleUpAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.subtitleCycleDownAction.icon.name
        text: FlownexPlayerApp.actions.subtitleCycleDownAction.text
        onTriggered: FlownexPlayerApp.actions.subtitleCycleDownAction.trigger()
    }

}
