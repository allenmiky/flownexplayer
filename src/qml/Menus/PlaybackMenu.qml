/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer

FlatMenu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Playback")

    FlatMenuItem { action: FlownexPlayerApp.actions.playPauseAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.stopAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.playNextAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.playPreviousAction }

    FlatMenuItem { action: FlownexPlayerApp.actions.restartPlaybackAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.setLoopAction }

    FlatMenuSeparator {}

    FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedIncreaseAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedDecreaseAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.playbackSpeedResetAction }

    FlatMenuSeparator {}

    FlatMenu {
        title: KI18n.i18nc("@title:menu", "Seek")
        FlatMenuItem { action: FlownexPlayerApp.actions.seekForwardSmallAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekBackwardSmallAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.seekForwardMediumAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekBackwardMediumAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.seekForwardBigAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekBackwardBigAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.seekNextSubtitleAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekPreviousSubtitleAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.seekNextChapterAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekPreviousChapterAction }

        FlatMenuSeparator {}

        FlatMenuItem { action: FlownexPlayerApp.actions.frameStepForwardAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.frameStepBackwardAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.seekToWatchLaterPositionAction }
    }
}
