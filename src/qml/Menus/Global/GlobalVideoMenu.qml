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

    title: KI18n.i18nc("@title:menu", "&Video")

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.toggleDeinterlacingAction.icon.name
        text: FlownexPlayerApp.actions.toggleDeinterlacingAction.text
        onTriggered: FlownexPlayerApp.actions.toggleDeinterlacingAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.zoomInAction.icon.name
        text: FlownexPlayerApp.actions.zoomInAction.text
        onTriggered: FlownexPlayerApp.actions.zoomInAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.zoomOutAction.icon.name
        text: FlownexPlayerApp.actions.zoomOutAction.text
        onTriggered: FlownexPlayerApp.actions.zoomOutAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.zoomResetAction.icon.name
        text: FlownexPlayerApp.actions.zoomResetAction.text
        onTriggered: FlownexPlayerApp.actions.zoomResetAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.screenshotAction.icon.name
        text: FlownexPlayerApp.actions.screenshotAction.text
        onTriggered: FlownexPlayerApp.actions.screenshotAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.rotateClockwiseAction.icon.name
        text: FlownexPlayerApp.actions.rotateClockwiseAction.text
        onTriggered: FlownexPlayerApp.actions.rotateClockwiseAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.rotateCounterClockwiseAction.icon.name
        text: FlownexPlayerApp.actions.rotateCounterClockwiseAction.text
        onTriggered: FlownexPlayerApp.actions.rotateCounterClockwiseAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.videoPanXLeftAction.icon.name
        text: FlownexPlayerApp.actions.videoPanXLeftAction.text
        onTriggered: FlownexPlayerApp.actions.videoPanXLeftAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.videoPanXRightAction.icon.name
        text: FlownexPlayerApp.actions.videoPanXRightAction.text
        onTriggered: FlownexPlayerApp.actions.videoPanXRightAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.videoPanYUpAction.icon.name
        text: FlownexPlayerApp.actions.videoPanYUpAction.text
        onTriggered: FlownexPlayerApp.actions.videoPanYUpAction.trigger()
    }

    Labs.MenuItem {
        icon.name: FlownexPlayerApp.actions.videoPanYDownAction.icon.name
        text: FlownexPlayerApp.actions.videoPanYDownAction.text
        onTriggered: FlownexPlayerApp.actions.videoPanYDownAction.trigger()
    }

    Labs.Menu {
        title: KI18n.i18nc("@title:menu", "Adjustments")

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.contrastUpAction.icon.name
            text: FlownexPlayerApp.actions.contrastUpAction.text
            onTriggered: FlownexPlayerApp.actions.contrastUpAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.contrastDownAction.icon.name
            text: FlownexPlayerApp.actions.contrastDownAction.text
            onTriggered: FlownexPlayerApp.actions.contrastDownAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.contrastResetAction.icon.name
            text: FlownexPlayerApp.actions.contrastResetAction.text
            onTriggered: FlownexPlayerApp.actions.contrastResetAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.brightnessUpAction.icon.name
            text: FlownexPlayerApp.actions.brightnessUpAction.text
            onTriggered: FlownexPlayerApp.actions.brightnessUpAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.brightnessDownAction.icon.name
            text: FlownexPlayerApp.actions.brightnessDownAction.text
            onTriggered: FlownexPlayerApp.actions.brightnessDownAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.brightnessResetAction.icon.name
            text: FlownexPlayerApp.actions.brightnessResetAction.text
            onTriggered: FlownexPlayerApp.actions.brightnessResetAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.gammaUpAction.icon.name
            text: FlownexPlayerApp.actions.gammaUpAction.text
            onTriggered: FlownexPlayerApp.actions.gammaUpAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.gammaDownAction.icon.name
            text: FlownexPlayerApp.actions.gammaDownAction.text
            onTriggered: FlownexPlayerApp.actions.gammaDownAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.gammaResetAction.icon.name
            text: FlownexPlayerApp.actions.gammaResetAction.text
            onTriggered: FlownexPlayerApp.actions.gammaResetAction.trigger()
        }

        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.saturationUpAction.icon.name
            text: FlownexPlayerApp.actions.saturationUpAction.text
            onTriggered: FlownexPlayerApp.actions.saturationUpAction.trigger()
        }
        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.saturationDownAction.icon.name
            text: FlownexPlayerApp.actions.saturationDownAction.text
            onTriggered: FlownexPlayerApp.actions.saturationDownAction.trigger()
        }
        Labs.MenuItem {
            icon.name: FlownexPlayerApp.actions.saturationResetAction.icon.name
            text: FlownexPlayerApp.actions.saturationResetAction.text
            onTriggered: FlownexPlayerApp.actions.saturationResetAction.trigger()
        }
    }
}
