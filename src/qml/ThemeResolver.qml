/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton

import QtQuick

import org.kde.flownexplayer
import org.kde.flownexplayer.settings

QtObject {
    // Delegate to FlownexPlayerTheme (default) or SystemTheme based on GeneralSettings.UseSystemTheme
    function getTheme() {
        return GeneralSettings.UseSystemTheme ? SystemTheme : FlownexPlayerTheme
    }

    // Convenience properties that resolve dynamically
    readonly property color black: getTheme().black
    readonly property color white: getTheme().white
    readonly property color accent: getTheme().accent
    readonly property color accentHover: getTheme().accentHover
    readonly property color accentPressed: getTheme().accentPressed
    readonly property color accentText: getTheme().accentText
    readonly property color gray800: getTheme().gray800
    readonly property color gray900: getTheme().gray900
    readonly property color gray50: getTheme().gray50
    readonly property color muted: getTheme().muted
    readonly property color black500: getTheme().black500
    readonly property color black600: getTheme().black600
    readonly property color dropOverlay: getTheme().dropOverlay
    readonly property color danger: getTheme().danger
    readonly property color warning: getTheme().warning
    readonly property color success: getTheme().success

    readonly property color background: getTheme().background
    readonly property color window: getTheme().window
    readonly property color surface: getTheme().surface
    readonly property color surfaceAlt: getTheme().surfaceAlt
    readonly property color surfaceHover: getTheme().surfaceHover
    readonly property color surfacePressed: getTheme().surfacePressed
    readonly property color border: getTheme().border
    readonly property color borderSubtle: getTheme().borderSubtle
    readonly property color sidebar: getTheme().sidebar
    readonly property color tabInactive: getTheme().tabInactive
    readonly property color tabHover: getTheme().tabHover

    readonly property color text: getTheme().text
    readonly property color textMuted: getTheme().textMuted
    readonly property color textSecondary: getTheme().textSecondary
    readonly property color textDisabled: getTheme().textDisabled
    readonly property color playlistActiveBlue: getTheme().playlistActiveBlue
    readonly property color radioBlue: getTheme().radioBlue

    readonly property color track: getTheme().track
    readonly property color menuBackground: getTheme().menuBackground
    readonly property color contextMenuBackground: getTheme().contextMenuBackground
    readonly property color menuHoverBackground: getTheme().menuHoverBackground
    readonly property color menuBorderOuter: getTheme().menuBorderOuter
    readonly property color menuBorderInner: getTheme().menuBorderInner
    readonly property color menuSeparatorDark: getTheme().menuSeparatorDark
    readonly property color menuSeparatorLight: getTheme().menuSeparatorLight
    readonly property color checkboxFill: getTheme().checkboxFill
    readonly property color checkboxBorder: getTheme().checkboxBorder
    readonly property color buttonSurface: getTheme().buttonSurface
    readonly property color buttonHover: getTheme().buttonHover
    readonly property color buttonPressed: getTheme().buttonPressed
    readonly property color buttonBorder: getTheme().buttonBorder

    readonly property color osdBackground: getTheme().osdBackground
    readonly property color tooltipBackground: getTheme().tooltipBackground

    readonly property int spacingXs: getTheme().spacingXs
    readonly property int spacingSm: getTheme().spacingSm
    readonly property int spacingMd: getTheme().spacingMd
    readonly property int spacingLg: getTheme().spacingLg
    readonly property int spacingXl: getTheme().spacingXl

    readonly property int controlHeight: getTheme().controlHeight
    readonly property int toolbarHeight: getTheme().toolbarHeight
    readonly property int footerHeight: getTheme().footerHeight
    readonly property int iconSize: getTheme().iconSize
    readonly property int toolbarPadding: getTheme().toolbarPadding
    readonly property int buttonSpacing: getTheme().buttonSpacing
    readonly property int sliderTrackHeight: getTheme().sliderTrackHeight
    readonly property int radius: getTheme().radius
    readonly property int smallRadius: getTheme().smallRadius
    readonly property int dialogRadius: getTheme().dialogRadius
    readonly property int minPlaylistWidth: getTheme().minPlaylistWidth
    readonly property int minWindowWidth: getTheme().minWindowWidth

    readonly property string colorSchemeName: getTheme().colorSchemeName
}