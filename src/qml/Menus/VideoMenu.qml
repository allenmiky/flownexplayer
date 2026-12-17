/*
 * SPDX-FileCopyrightText: 2021 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick.Controls

import org.kde.ki18n

import org.kde.flownexplayer

FlatMenu {
    id: root

    title: KI18n.i18nc("@title:menu", "&Video")

    FlatMenuItem { action: FlownexPlayerApp.actions.toggleDeinterlacingAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.zoomInAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.zoomOutAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.zoomResetAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.screenshotAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.rotateClockwiseAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.rotateCounterClockwiseAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.videoPanXLeftAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.videoPanXRightAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.videoPanYUpAction }
    FlatMenuItem { action: FlownexPlayerApp.actions.videoPanYDownAction }

    FlatMenu {
        title: KI18n.i18nc("@title:menu", "Adjustments")

        FlatMenuItem { action: FlownexPlayerApp.actions.contrastUpAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.contrastDownAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.contrastResetAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.brightnessUpAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.brightnessDownAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.brightnessResetAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.gammaUpAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.gammaDownAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.gammaResetAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.saturationUpAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.saturationDownAction }
        FlatMenuItem { action: FlownexPlayerApp.actions.saturationResetAction }
    }
}
