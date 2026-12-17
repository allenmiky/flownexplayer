/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import Qt.labs.platform as Labs

import org.kde.ki18n

import org.kde.flownexplayer

Labs.Menu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Playback")

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playPauseAction.icon.name
        text: FlownexPlayerApp.actions.playPauseAction.text
        onTriggered: FlownexPlayerApp.actions.playPauseAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.stopAction.icon.name
        text: FlownexPlayerApp.actions.stopAction.text
        onTriggered: FlownexPlayerApp.actions.stopAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playNextAction.icon.name
        text: FlownexPlayerApp.actions.playNextAction.text
        onTriggered: FlownexPlayerApp.actions.playNextAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playPreviousAction.icon.name
        text: FlownexPlayerApp.actions.playPreviousAction.text
        onTriggered: FlownexPlayerApp.actions.playPreviousAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.restartPlaybackAction.icon.name
        text: FlownexPlayerApp.actions.restartPlaybackAction.text
        onTriggered: FlownexPlayerApp.actions.restartPlaybackAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.setLoopAction.icon.name
        text: FlownexPlayerApp.actions.setLoopAction.text
        onTriggered: FlownexPlayerApp.actions.setLoopAction.trigger()
    }

    Labs.MenuSeparator {}

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playbackSpeedIncreaseAction.icon.name
        text: FlownexPlayerApp.actions.playbackSpeedIncreaseAction.text
        onTriggered: FlownexPlayerApp.actions.playbackSpeedIncreaseAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playbackSpeedDecreaseAction.icon.name
        text: FlownexPlayerApp.actions.playbackSpeedDecreaseAction.text
        onTriggered: FlownexPlayerApp.actions.playbackSpeedDecreaseAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.playbackSpeedResetAction.icon.name
        text: FlownexPlayerApp.actions.playbackSpeedResetAction.text
        onTriggered: FlownexPlayerApp.actions.playbackSpeedResetAction.trigger()
    }

    Labs.MenuSeparator {}

    Labs.Menu {
        title: KI18n.i18nc("@title:menu", "Seek")
        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekForwardSmallAction.icon.name
            text: FlownexPlayerApp.actions.seekForwardSmallAction.text
            onTriggered: FlownexPlayerApp.actions.seekForwardSmallAction.trigger()
        }
        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekBackwardSmallAction.icon.name
            text: FlownexPlayerApp.actions.seekBackwardSmallAction.text
            onTriggered: FlownexPlayerApp.actions.seekBackwardSmallAction.trigger()
        }

        Labs.MenuSeparator {}

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekForwardMediumAction.icon.name
            text: FlownexPlayerApp.actions.seekForwardMediumAction.text
            onTriggered: FlownexPlayerApp.actions.seekForwardMediumAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekBackwardMediumAction.icon.name
            text: FlownexPlayerApp.actions.seekBackwardMediumAction.text
            onTriggered: FlownexPlayerApp.actions.seekBackwardMediumAction.trigger()
        }

        Labs.MenuSeparator {}

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekForwardBigAction.icon.name
            text: FlownexPlayerApp.actions.seekForwardBigAction.text
            onTriggered: FlownexPlayerApp.actions.seekForwardBigAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekBackwardBigAction.icon.name
            text: FlownexPlayerApp.actions.seekBackwardBigAction.text
            onTriggered: FlownexPlayerApp.actions.seekBackwardBigAction.trigger()
        }

        Labs.MenuSeparator {}

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekNextSubtitleAction.icon.name
            text: FlownexPlayerApp.actions.seekNextSubtitleAction.text
            onTriggered: FlownexPlayerApp.actions.seekNextSubtitleAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekPreviousSubtitleAction.icon.name
            text: FlownexPlayerApp.actions.seekPreviousSubtitleAction.text
            onTriggered: FlownexPlayerApp.actions.seekPreviousSubtitleAction.trigger()
        }

        Labs.MenuSeparator {}

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekNextChapterAction.icon.name
            text: FlownexPlayerApp.actions.seekNextChapterAction.text
            onTriggered: FlownexPlayerApp.actions.seekNextChapterAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekPreviousChapterAction.icon.name
            text: FlownexPlayerApp.actions.seekPreviousChapterAction.text
            onTriggered: FlownexPlayerApp.actions.seekPreviousChapterAction.trigger()
        }

        Labs.MenuSeparator {}

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.frameStepForwardAction.icon.name
            text: FlownexPlayerApp.actions.frameStepForwardAction.text
            onTriggered: FlownexPlayerApp.actions.frameStepForwardAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.frameStepBackwardAction.icon.name
            text: FlownexPlayerApp.actions.frameStepBackwardAction.text
            onTriggered: FlownexPlayerApp.actions.frameStepBackwardAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.seekToWatchLaterPositionAction.icon.name
            text: FlownexPlayerApp.actions.seekToWatchLaterPositionAction.text
            onTriggered: FlownexPlayerApp.actions.seekToWatchLaterPositionAction.trigger()
        }
    }
}
