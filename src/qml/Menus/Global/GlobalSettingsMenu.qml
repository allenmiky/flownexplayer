/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import Qt.labs.platform as Labs

import org.kde.ki18n

Labs.Menu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Settings")

    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "General")
        onTriggered: {
            FlownexPlayerApp.actions.configureGeneralAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Osd")
        onTriggered: {
            FlownexPlayerApp.actions.configureOsdAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Playback")
        onTriggered: {
            FlownexPlayerApp.actions.configurePlaybackAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Video")
        onTriggered: {
            FlownexPlayerApp.actions.configureVideoAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Audio")
        onTriggered: {
            FlownexPlayerApp.actions.configureAudioAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Subtitles")
        onTriggered: {
            FlownexPlayerApp.actions.configureSubtitlesAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Playlist")
        onTriggered: {
            FlownexPlayerApp.actions.configurePlaylistAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Mouse")
        onTriggered: {
            FlownexPlayerApp.actions.configureMouseAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Shortcuts")
        icon.name: "configure-shortcuts"
        onTriggered: {
            FlownexPlayerApp.actions.configureShortcutsAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Custom Commands")
        onTriggered: {
            FlownexPlayerApp.actions.configureCustomCommandsAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Database")
        onTriggered: {
            FlownexPlayerApp.actions.configureDatabaseAction.trigger()
        }
    }
    Labs.MenuItem {
        text: KI18n.i18nc("@action:inmenu", "Debug")
        onTriggered: {
            FlownexPlayerApp.actions.configureDebugAction.trigger()
        }
    }
}
