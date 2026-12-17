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

    title: KI18n.i18nc("@title:menu", "&Audio")

    AudioTracksMenu {
        id: audioMenu

        m_mpv: root.m_mpv

        y: parent.height
        title: KI18n.i18nc("@title:menu", "&Track")
    }

    FlatMenuSeparator {}

    FlatMenuItem {
        action: FlownexPlayerApp.actions.muteAction
        checkable: true
        checked: root.m_mpv.mute
    }
    FlatMenuItem { action: FlownexPlayerApp.actions.volumeUpAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.volumeDownAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.audioCycleUpAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.audioCycleDownAction }
}
