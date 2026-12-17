# Plan: Haruna → Flownex Player rebrand verification & closure

## Goal
Confirm the Haruna → Flownex Player rebrand is complete across all in-scope source/config files, and capture remaining validation/cleanup steps. No source changes are required unless a gap is found during validation.

## Scope (per user)
In scope: all source/config files **excluding** `build/`, `.git/`, `po/`.
Renames applied:
- `haruna` → `flownexplayer` (lowercase slug): CMake project/target, QML module URI, binary, config paths, DBus, MPRIS, icon name
- `Haruna` → `FlownexPlayer` (PascalCase): C++ classes, QML singletons, component names
- Display name "Flownex Player": app name, window title, about dialog, desktop `Name=`, metainfo `<name>`
- File/dir renames: `FlownexPlayerTheme.qml`, `src/qml/FlownexPlayer/`, `FlownexIcon.qml`, `*-apps-flownexplayer.*` icons (11 sizes + symbolic), `.desktop`, `.metainfo.xml`, color scheme, `data/flownex-icons/`, `config-flownexplayer.h.cmake`, screenshot
- Icons regenerated from `flownex_icon.png` (1024×1024)

## Verification findings (already complete in working tree)

### Source/config — zero `haruna`/`Haruna` branding
- `src/CMakeLists.txt:12` `qt_add_executable(flownexplayer)`; `:106` `qt_add_qml_module(flownexplayer URI org.kde.flownexplayer)`; `:49` `QT_QML_OUTPUT_DIRECTORY`/logging `IDENTIFIER "FlownexPlayerGeneral"` `CATEGORY_NAME "org.kde.flownexplayer.general"`
- `CMakeLists.txt:9` `project(flownexplayer ...)`; `:48` `VARIABLE_PREFIX FLOWNEXPLAYER`
- `config-flownexplayer.h.cmake` present (replaced `config-haruna.h.cmake`)
- `src/main.cpp:42` `QApplication::setApplicationName(u"Flownex Player")`; `:98` `engine.loadFromModule("org.kde.flownexplayer", "Main")`; `:53` `QIcon::fromTheme(u"apps-flownexplayer")`
- `src/application.cpp:183` `setComponentName(u"flownexplayer")`; `:184` `setDisplayName(...,"Flownex Player")`; `:191` `setDesktopFileName(u"org.kde.flownexplayer")`; `:303` color scheme name `FlownexPlayer PotPlayer Dark`
- `src/application.h:44` `QML_NAMED_ELEMENT(FlownexPlayerApp)`
- `src/mpris/mpriscontroller.cpp:74` `registerService(u"org.mpris.MediaPlayer2.flownexplayer")`; `:75` `/org/mpris/MediaPlayer2`
- `src/mprisitem.cpp:304` track path `/org/kde/flownexplayer/track/%1`
- `src/mpv/mpvitem.cpp:721` Unity signal path `/org/kde/flownexplayer`
- `src/lockmanager.cpp:49` inhibit reason `org.kde.flownexplayer`
- `src/Settings/videosettings.kcfg:11`, `subtitlessettings.kcfg:11` `kcfgfile name="flownexplayer/flownexplayer.conf"`
- `src/qml/Main.qml:96` window title `i18nc("@title:window", "Flownex Player")`
- `src/qml/FlownexPlayerTheme.qml`, `src/qml/FlownexPlayer/Components/FlownexIcon.qml` present

### Data — zero `haruna` branding (only unrelated translation words `reiniciar`/`reinici`)
- `data/org.kde.flownexplayer.desktop:8` `Name=Flownex Player`; `:112` `Exec=flownexplayer`; `:113` `Icon=apps-flownexplayer`; `:119` `StartupWMClass=flownexplayer`
- `data/org.kde.flownexplayer.metainfo.xml:8` `<name>Flownex Player</name>`; `:43` `<id>org.kde.flownexplayer</id>`
- `data/color-schemes/FlownexPlayerPotPlayerDark.colors` present
- `data/flownex-icons/` present (renamed from `rein-icons/`)
- `data/icons/*-apps-flownexplayer.*` 11 sizes + `sc-apps-flownexplayer.svg` symbolic
- `data/screenshots/flownexplayer-dark.png` present
- `data/CMakeLists.txt` lists flownex icons and installs flownex desktop/metainfo

### Docs/manifests — clean
- `README.md`: "FlownexPlayer", `org.kde.flownexplayer` flatpak ID, screenshot `flownexplayer-dark.png`
- `.flatpak-manifest.yml`, `snapcraft.yaml`, `Messages.sh`, `.kde-ci.yml`, `.gitlab-ci.yml`, `org.freedesktop.ScreenSaver.xml`, `REUSE.toml`: no `haruna`/`Haruna` matches
- `*.md` files: no `haruna`/`Haruna` matches

### Build
- `build/` configured (`build.ninja` present); `build/bin/flownexplayer` binary built (~88 MB)
- New build artifacts present: `flownexplayer_autogen`, `flownexplayer_qmltyperegistrations.cpp`, `flownexplayer-version.h`, `src/config-flownexplayer.h`

## Remaining items (not source changes)

1. **Stale build artifacts from previous `haruna` build** (expected; `build/` excluded from renames): ~~DONE — clean rebuild performed~~
   - `rm -rf build` + reconfigure + rebuild completed (exit 0). `build/bin/haruna` and `build/src/*haruna*` removed; only `flownexplayer_*` artifacts remain.

2. **`po/` directory (excluded per user)**:
   - All `*.po` files still carry `haruna` package header, msgids ("Haruna", "About Haruna", "Sponsor Haruna"), and old source references (`src/qml/Haruna/Components/...`).
   - This is EXPECTED and out of scope. Translations are refreshed via the i18n workflow (`Messages.sh` / `lupdate` + Weblate), not by this rebrand.

3. **`src/Utilities/systemutils.cpp:38-60` `isHanaInstalled()`/`openHana()` using `org.kde.hana`**:
   - Investigated: `hana` is a **different** application, not a leftover `haruna` reference. Leave unchanged.

## Validation steps (execution agent)
1. `rm -rf build && cmake -S . -B build -G Ninja` (clean configure)
2. `cmake --build build --target flownexplayer` (expect full build success)
3. `./build/bin/flownexplayer` (binary launches)
4. Confirm zero in-scope `haruna`/`Haruna` branding:
   - `rg -i 'haruna' src data CMakeLists.txt *.md *.yml *.yaml *.sh *.xml *.toml --glob '!po' --glob '!build' --glob '!.git'` → expect only unrelated `reiniciar`-type words / none
5. Confirm `build/bin/flownexplayer` exists and is the `flownexplayer` binary (no `haruna` binary).

## Rollback
Git working tree; rebrand is a set of renames/content replacements. Revert with `git checkout -- <files>` / `git restore` if a regression is found (does not touch excluded `po/` or `build/`).

## Completion notes (code mode)
- Found and fixed a leftover branding string in `src/qml/MpvVideo.qml`: the no-media placeholder was still labeled `ReinPlayer` (id `reinPlaceholder`, text `"R"`+`"einPlayer"`). Renamed id to `flownexPlaceholder` and text to `"F"`+`"lownex Player"` so it displays **"Flownex Player"**, matching the comment and display-name spec. `src/qml/MpvVideo.qml:332-363`.
- Clean rebuild from scratch succeeded: `rm -rf build && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_INSTALL_PREFIX=/home/kaifo/.local -DBUILD_TESTING=ON && cmake --build build --target flownexplayer` → exit 0. `build/bin/flownexplayer` (ELF, 88 MB) produced; stale `build/bin/haruna` and `build/src/*haruna*` removed. Re-run reports `ninja: no work to do`.
- `po/` (excluded) still references `haruna` and old `src/qml/Haruna/...` paths — expected, handled via i18n workflow, not code.

## Open questions / decisions
None — all rebrand decisions were specified by the user and verified complete. Only open item is whether to run the clean rebuild to remove stale `haruna` build artifacts (recommended, low risk).