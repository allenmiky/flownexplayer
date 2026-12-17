/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer

Loader {
    id: root

    required property MpvVideo m_mpv

    function open() : void {
        if (!root.active) {
            root.active = true
            root.loaded.connect(function() {
                root.open()
            })
            return
        }

        const contextMenu = root.item as Menu
        contextMenu.popup()
    }

    function close() : void {
        root.active = false
    }

    active: false
    asynchronous: true
    sourceComponent: FlatMenu {

        onClosed: root.active = false

        FlatMenuItem { action: FlownexPlayerApp.actions.playPauseAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.playNextAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.playPreviousAction }
        FlatMenu {
            title: KI18n.i18nc("@title:menu", "Playback Speed")
            FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedIncreaseAction }
            FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedDecreaseAction }
            FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedResetAction }
        }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.openFileAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.openFolderAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.openUrlAction }

        FlatMenuSeparator {}

        VideoMenu {}
        AudioMenu {
            m_mpv: root.m_mpv
        }
        SubtitlesMenu {
            m_mpv: root.m_mpv
        }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.configureAction }
    }
}