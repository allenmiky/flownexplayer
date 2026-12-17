/*
 * SPDX-FileCopyrightText: 2026 FlownexPlayer contributors
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton

import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami

QtObject {
    // Map system palette colors to FlownexPlayerTheme property names
    readonly property color black: Kirigami.Theme.backgroundColor
    readonly property color white: Kirigami.Theme.textColor
    readonly property color accent: Kirigami.Theme.highlightColor
    readonly property color accentHover: Qt.lighter(Kirigami.Theme.highlightColor, 1.1)
    readonly property color accentPressed: Qt.darker(Kirigami.Theme.highlightColor, 1.1)
    readonly property color accentText: Kirigami.Theme.highlightedTextColor
    readonly property color gray800: Qt.darker(Kirigami.Theme.backgroundColor, 1.2)
    readonly property color gray900: Kirigami.Theme.backgroundColor
    readonly property color gray50: Kirigami.Theme.textColor
    readonly property color muted: Qt.darker(Kirigami.Theme.textColor, 1.3)
    readonly property color black500: Qt.darker(Kirigami.Theme.textColor, 1.5)
    readonly property color black600: Qt.darker(Kirigami.Theme.textColor, 1.8)
    readonly property color dropOverlay: Qt.rgba(0, 0, 0, 0.7)
    readonly property color danger: Kirigami.Theme.negativeTextColor
    readonly property color warning: Kirigami.Theme.positiveTextColor
    readonly property color success: Kirigami.Theme.neutralTextColor

    // Surfaces
    readonly property color background: Kirigami.Theme.backgroundColor
    readonly property color window: Kirigami.Theme.backgroundColor
    readonly property color surface: Kirigami.Theme.viewBackgroundColor
    readonly property color surfaceAlt: Qt.lighter(Kirigami.Theme.viewBackgroundColor, 1.1)
    readonly property color surfaceHover: Qt.lighter(Kirigami.Theme.viewBackgroundColor, 1.05)
    readonly property color surfacePressed: Qt.darker(Kirigami.Theme.viewBackgroundColor, 1.05)
    readonly property color border: Kirigami.Theme.dividerColor
    readonly property color borderSubtle: Qt.darker(Kirigami.Theme.dividerColor, 1.2)
    readonly property color sidebar: Kirigami.Theme.viewBackgroundColor
    readonly property color tabInactive: Kirigami.Theme.viewBackgroundColor
    readonly property color tabHover: Qt.lighter(Kirigami.Theme.viewBackgroundColor, 1.05)

    // Content
    readonly property color text: Kirigami.Theme.textColor
    readonly property color textMuted: Qt.darker(Kirigami.Theme.textColor, 1.3)
    readonly property color textSecondary: Qt.darker(Kirigami.Theme.textColor, 1.1)
    readonly property color textDisabled: Qt.darker(Kirigami.Theme.textColor, 1.8)
    readonly property color playlistActiveBlue: Kirigami.Theme.highlightColor
    readonly property color radioBlue: Kirigami.Theme.highlightColor

    // Controls & Menus
    readonly property color track: Kirigami.Theme.highlightColor
    readonly property color menuBackground: Kirigami.Theme.viewBackgroundColor
    readonly property color contextMenuBackground: Kirigami.Theme.viewBackgroundColor
    readonly property color menuHoverBackground: Kirigami.Theme.highlightColor
    readonly property color menuBorderOuter: Kirigami.Theme.dividerColor
    readonly property color menuBorderInner: Qt.darker(Kirigami.Theme.dividerColor, 1.2)
    readonly property color menuSeparatorDark: Qt.darker(Kirigami.Theme.dividerColor, 1.2)
    readonly property color menuSeparatorLight: Qt.lighter(Kirigami.Theme.dividerColor, 1.2)
    readonly property color checkboxFill: Kirigami.Theme.viewBackgroundColor
    readonly property color checkboxBorder: Kirigami.Theme.dividerColor
    readonly property color buttonSurface: Kirigami.Theme.buttonBackgroundColor
    readonly property color buttonHover: Qt.lighter(Kirigami.Theme.buttonBackgroundColor, 1.1)
    readonly property color buttonPressed: Qt.darker(Kirigami.Theme.buttonBackgroundColor, 1.1)
    readonly property color buttonBorder: Kirigami.Theme.dividerColor

    // Overlays
    readonly property color osdBackground: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b, 0.95)
    readonly property color tooltipBackground: Kirigami.Theme.viewBackgroundColor

    // Metrics - same as FlownexPlayerTheme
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

    readonly property string colorSchemeName: "System"
}