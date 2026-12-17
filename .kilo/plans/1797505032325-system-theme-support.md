# Plan: Add Optional System Theme Support

## Goal
Add system theme support (KDE color scheme / system palette) as an optional feature without breaking the existing custom FlownexPlayer PotPlayer Dark theme.

## Key Decision
- **Default**: Keep custom FlownexPlayer theme unchanged (no breaking change)
- **Optional**: New setting `useSystemTheme` (bool, default `false`) — when enabled, QML reads colors from system/KDE palette instead of hardcoded `FlownexPlayerTheme` singleton

## Current State
- `src/qml/FlownexPlayerTheme.qml` — singleton with hardcoded colors (`accent`, `surfaceHover`, `buttonHover`, etc.)
- All QML components reference `FlownexPlayerTheme.*` directly
- `src/application.cpp` `activateColorScheme()` sets QPalette but QML ignores it
- `colorSchemeName` = "FlownexPlayer PotPlayer Dark"

## Design

### 1. New QML singleton: `SystemTheme.qml`
- Reads system colors via `KColorScheme` / `QPalette`
- Exposes same property names as `FlownexPlayerTheme` (so components can swap source)
- Properties: `accent`, `surface`, `surfaceHover`, `buttonHover`, `text`, etc.

### 2. Add `useSystemTheme` setting
- Add to `playlistsettings.kcfg` or `generalsettings.kcfg` (new group entry)
- Default: `false` (preserves original theme)
- QML-accessible via settings singleton

### 3. Theme selector in QML components
- Each component uses a helper/property that resolves to either `FlownexPlayerTheme` or `SystemTheme` based on `useSystemTheme`
- Simplest approach: a `Theme` singleton wrapper that delegates to the active theme source

### 4. No removal of existing code
- `FlownexPlayerTheme.qml` stays untouched
- All existing components keep working identically when `useSystemTheme=false`

## Risks
- System colors may not cover all custom properties (e.g., `accentText`, `playlistActiveBlue`) — need fallbacks
- `FlownexIcon` tinting uses `FlownexPlayerTheme.accent` — system theme may need equivalent
- Dark/Light system scheme handling — FlownexPlayer is dark-themed by default; system light scheme may look off

## Validation
1. Build succeeds: `cmake --build build`
2. App runs without QML errors
3. With `useSystemTheme=false` (default): app looks exactly as before (no visual regression)
4. With `useSystemTheme=true`: colors reflect system KDE scheme

## Rollback
- Revert `useSystemTheme` setting default to `false` — original theme unaffected

## Open Question (ask user)
- Should `useSystemTheme` be a per-session setting or persist in config? (Recommendation: persist in `generalsettings.kcfg`)

---

## Implementation Tasks
1. Add `useSystemTheme` bool setting to `generalsettings.kcfg` (default `false`)
2. Create `src/qml/SystemTheme.qml` singleton reading system palette colors
3. Create `src/qml/ThemeResolver.qml` singleton that delegates to `FlownexPlayerTheme` or `SystemTheme` based on setting
4. Update key QML components (Header, Footer, VolumeSlider, Osd, MenuBarLoader, HProgressBar) to use `ThemeResolver` instead of `FlownexPlayerTheme` directly
5. Build and test both modes

---

**Note**: Original FlownexPlayer theme is preserved by default. System theme is opt-in only.
