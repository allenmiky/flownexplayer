/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.ki18n
import org.kde.flownexplayer

FlatMenu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Settings")

    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureGeneralAction
        text: KI18n.i18nc("@action:inmenu", "General")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureOsdAction
        text: KI18n.i18nc("@action:inmenu", "Osd")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configurePlaybackAction
        text: KI18n.i18nc("@action:inmenu", "Playback")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureVideoAction
        text: KI18n.i18nc("@action:inmenu", "Video")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureAudioAction
        text: KI18n.i18nc("@action:inmenu", "Audio")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureSubtitlesAction
        text: KI18n.i18nc("@action:inmenu", "Subtitles")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configurePlaylistAction
        text: KI18n.i18nc("@action:inmenu", "Playlist")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureMouseAction
        text: KI18n.i18nc("@action:inmenu", "Mouse")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureShortcutsAction
        text: KI18n.i18nc("@action:inmenu", "Shortcuts")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureCustomCommandsAction
        text: KI18n.i18nc("@action:inmenu", "Custom Commands")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureDatabaseAction
        text: KI18n.i18nc("@action:inmenu", "Database")
    }
    FlatMenuItem {
        action: FlownexPlayerApp.actions.configureDebugAction
        text: KI18n.i18nc("@action:inmenu", "Debug")
    }
}
