/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton

import QtQuick

// Flownex Player-style dark palette: black/gray surfaces with a yellow accent.
// Keep in sync with data/color-schemes/FlownexPlayerPotPlayerDark.colors and
// Application::activateColorScheme's fallback palette.
QtObject {
    // Flownex Player core palette (matched to PotPlayer flat dark skin)
    readonly property color black: "#000000"
    readonly property color white: "#FFFFFF"
    readonly property color accent: "#EAD300"
    readonly property color accentHover: "#F2DF3B"
    readonly property color accentPressed: "#C9B600"
    readonly property color accentText: "#000000"
    readonly property color gray800: "#3B3B3B"
    readonly property color gray900: "#1E1E1E"
    readonly property color gray50: "#F6F6F6"
    readonly property color muted: "#B0B0B0"
    readonly property color black500: "#6D6D6D"
    readonly property color black600: "#555555"
    readonly property color dropOverlay: "#C21A1A1A"
    readonly property color danger: "#F44336"
    readonly property color warning: "#FF9800"
    readonly property color success: "#4CAF50"

    // Surfaces - completely flat, no hover/pressed variations
    readonly property color background: "#0F0F0F"
    readonly property color window: "#1E1E1E"
    readonly property color surface: "#1E1E1E"
    readonly property color surfaceAlt: "#1E1E1E"
    readonly property color surfaceHover: "#1E1E1E"
    readonly property color surfacePressed: "#1E1E1E"
    readonly property color border: "#000000"
    readonly property color borderSubtle: "#000000"
    readonly property color sidebar: "#1E1E1E"
    readonly property color tabInactive: "#1E1E1E"
    readonly property color tabHover: "#1E1E1E"

    // Content
    readonly property color text: "#FFFFFF"
    readonly property color textMuted: "#B0B0B0"
    readonly property color textSecondary: "#CCCCCC"
    readonly property color textDisabled: "#757575"
    readonly property color playlistActiveBlue: "#5FA6E8"
    readonly property color radioBlue: "#4EA3F5"

    // Controls & Menus - completely flat
    readonly property color track: "#555555"
    readonly property color menuBackground: "#3B3B3B"
    readonly property color contextMenuBackground: "#3B3B3B"
    readonly property color menuHoverBackground: "#141414"
    readonly property color menuBorderOuter: "#000000"
    readonly property color menuBorderInner: "#000000"
    readonly property color menuSeparatorDark: "#000000"
    readonly property color menuSeparatorLight: "#000000"
    readonly property color checkboxFill: "#1E1E1E"
    readonly property color checkboxBorder: "#000000"
    readonly property color buttonSurface: "#1E1E1E"
    readonly property color buttonHover: "#1E1E1E"
    readonly property color buttonPressed: "#1E1E1E"
    readonly property color buttonBorder: "#000000"

    // Overlays
    readonly property color osdBackground: "#F21E1E1E"
    readonly property color tooltipBackground: "#1E1E1E"

    // Metrics
    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 16
    readonly property int spacingLg: 24
    readonly property int spacingXl: 32

    readonly property int controlHeight: 30
    readonly property int toolbarHeight: 28
    readonly property int footerHeight: 51
    readonly property int iconSize: 16
    readonly property int toolbarPadding: 0
    readonly property int buttonSpacing: 0
    readonly property int sliderTrackHeight: 2
    readonly property int radius: 0
    readonly property int smallRadius: 2
    readonly property int dialogRadius: 0
    readonly property int minPlaylistWidth: 250
    readonly property int minWindowWidth: 420

    readonly property string colorSchemeName: "FlownexPlayer PotPlayer Dark"
}
