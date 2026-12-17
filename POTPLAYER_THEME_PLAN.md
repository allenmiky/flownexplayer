# FlownexPlayer Compact Flat Theme (PotPlayer-inspired) — Theming Plan

## Goal

Restyle FlownexPlayer's default interface into a compact, flat, dark media-player skin inspired by
PotPlayer: slim toolbars, icon-first controls, thin seek/volume bars, restrained borders, a muted
charcoal palette and a single cyan-blue accent. All existing functionality (playlist, seek preview,
chapters, floating footer, colour-scheme support) must keep working.

## Design principles

1. **Compact** — 28 px buttons, 32 px header, 34 px footer, single-row footer controls.
2. **Flat** — no gradients, no drop shadows on controls, 2–3 px radii, 1 px hairline borders.
3. **Quiet chrome** — dark charcoal surfaces, icons in soft white, accent reserved for state
   (progress fill, active/checked controls, focus).
4. **PotPlayer-like control bar** — play/pause, previous/next, time, thin seek bar, mute, thin
   volume bar and playlist toggle in one row; title stays in the window title and playlist.
5. **Opt-out friendly** — a new "Compact flat theme" setting (default on) applies the palette;
   turning it off restores the user-selected KDE colour scheme. Layout restyle remains.

## Palette tokens (`FlownexPlayerTheme` QML singleton)

| Token | Hex | Role |
|---|---|---|
| `background` | `#17191c` | deepest video surround / view base |
| `window` | `#1b1e22` | main window background |
| `surface` | `#22262b` | header, footer, playlist panel |
| `surfaceAlt` | `#292e35` | alternate rows, menus |
| `surfaceHover` | `#313740` | hovered control |
| `surfacePressed` | `#3a414b` | pressed control |
| `border` | `#343b45` | hairline borders |
| `borderSubtle` | `#2c323a` | inner dividers |
| `text` | `#e8eaed` | primary text/icons |
| `textMuted` | `#9aa1aa` | time codes, secondary labels |
| `textDisabled` | `#666d77` | disabled icons/text |
| `accent` | `#3d9bf0` | progress fill, active state |
| `accentHover` | `#5aa9f5` | accent hover |
| `accentPressed` | `#2d80cf` | accent press |
| `accentText` | `#ffffff` | text on accent |
| `track` | `#3a414b` | seek/volume track |
| `danger` | `#ef5f5f` | errors / negative |

The same palette is shipped as the KDE colour scheme
`data/color-schemes/FlownexPlayerPotPlayerDark.colors` (`Name=FlownexPlayer PotPlayer Dark`) so menus, tooltips,
dialogs, scrollbars and the settings window inherit the flat dark look too.

## Metrics

| Token | Value |
|---|---|
| `controlHeight` | 28 |
| `footerHeight` | 34 |
| `toolbarHeight` | 32 |
| `iconSize` | 16 |
| `toolbarPadding` | 4 |
| `buttonSpacing` | 2 |
| `sliderTrackHeight` | 4 |
| `radius` | 3 |
| `smallRadius` | 2 |

## Component plan

### Foundation (Phase 1)
- `src/qml/FlownexPlayerTheme.qml` — palette + metrics singleton (registered in `org.kde.flownexplayer`).
- `src/qml/FlownexPlayer/Components/FlatIconButton.qml` — flat transparent ToolButton with hover/pressed
  rectangle, accent support, compact sizing.
- `data/color-schemes/FlownexPlayerPotPlayerDark.colors` — KDE colour scheme, installed to
  `${KDE_INSTALL_DATADIR}/color-schemes`.
- `GeneralSettings.CompactFlatTheme` (default `true`) + General settings checkbox.
- `Application::activateColorScheme` fallback palette when the scheme file is not installed yet.

### Main window chrome (Phase 1)
- `Header.qml` — 32 px flat toolbar, icon-only buttons, subtle divider, no heavy toolbar frame.
- `HamburgerMenu.qml` — flat icon button matching the header/footer controls.
- `MenuBarLoader.qml` — flat surface menu bar with bottom hairline.
- `Footer.qml` — single compact row: menu, playlist toggle, play/pause, previous/next, chapters,
  time, thin seek bar, mute, compact volume, playlist toggle; floating footer keeps auto-hide.
- `HProgressBar.qml` — 4 px rounded track centered in a 20 px hit area, accent progress fill,
  flat tooltip card; chapters, loop range, seekable ranges and preview retained.
- `VolumeSlider.qml` — 3 px flat track, accent fill, percentage label only on hover/press.
- `Osd.qml` — flat compact toast with hairline border.

### Playlist & side panels (Phase 2)
- `ResizeablePage.qml` / `Playlist.qml` — flat panel surface, 1 px edge, compact toolbar padding.
- `PlaylistItemDelegate.qml` — tighter row height, flat hover/selection, accent playing indicator.
- `PlaylistSectionDelegate.qml` — smaller section headers.
- `Transcript` items and tabs follow the shared palette.

### Menus & settings (Phase 3)
- Apply flat menu background/radius to shared menus and context menus.
- Compact settings sidebar/density; tie General > Interface controls to the new theme toggle.
- Verify high-contrast/accessibility states and all icon themes.

## Verification checklist

- [x] `Header`/`Footer` have no Qt/Kirigami runtime warnings at startup.
- [ ] Footer remains usable in `default` and `floating` styles, window resize still accounts for
      header/footer/menu bar heights.
- [ ] Seek bar: hover preview, drag seek, wheel seek, middle-click next chapter, right-click chapter
      popup, chapter markers, loop indicator and seekable ranges still work.
- [ ] Playlist overlay on/off, left/right positions and tabs render with the new panel style.
- [ ] Theme toggle off restores selected KDE colour scheme.
- [x] `cmake --build build` and `cmake --install build` succeed.

## Status

- Phase 1: implemented (theme palette, flat button, header/footer/menu bar, seek/volume bars,
  compact OSD, colour scheme + General toggle).
- Phase 2: implemented first pass (flat playlist/side panel, compact playlist rows/section headers,
  flat input popup). Needs visual polish + manual testing.
- Phase 3: planned (custom flat menu styling/density pass, accessibility checks, screenshot pass).
