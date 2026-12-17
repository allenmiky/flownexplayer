/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQml
import QtQuick
import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer

FlatMenu {
    id: root

    required property MpvVideo m_mpv

    title: KI18n.i18nc("@title:menu", "&Subtitles")

    SubtitleTracksMenu {
        m_mpv: root.m_mpv
        isPrimarySubtitleMenu: true
        title: KI18n.i18nc("@title:menu", "Primary Subtitle")
    }

    SubtitleTracksMenu {
        m_mpv: root.m_mpv
        isPrimarySubtitleMenu: false
        title: KI18n.i18nc("@title:menu", "Secondary Subtitle")
    }

    FlatMenuItem {
        action: FlownexPlayerApp.actions.toggleTranscriptAction
        enabled: root.m_mpv.playbackState !== MpvItem.PlaybackState.Stopped
    }

    FlatMenuSeparator {}

    FlatMenuItem {
        action: FlownexPlayerApp.actions.addExternalSubtitleAction
        enabled: root.m_mpv.currentUrl.toString() !== ""
    }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleIncreaseFontSizeAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleDecreaseFontSizeAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleMoveUpAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleMoveDownAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleQuickenAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleDelayAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleToggleAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleCycleUpAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.subtitleCycleDownAction }
}
