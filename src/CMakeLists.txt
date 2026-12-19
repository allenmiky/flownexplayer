#
# SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
#
# SPDX-License-Identifier: BSD-3-Clause
#

# DATA_ICONS is defined in data/CMakeLists.txt
ecm_add_app_icon(ICONS_SRCS ICONS ${DATA_ICONS})

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(flownexplayer)

target_sources(flownexplayer
    PRIVATE
    application.h application.cpp
    lockmanager.h lockmanager.cpp
    main.cpp
    models/actionsmodel.h models/actionsmodel.cpp
    models/chaptersmodel.h models/chaptersmodel.cpp
    models/customcommandsmodel.h models/customcommandsmodel.cpp
    models/fontsmodel.h models/fontsmodel.cpp
    models/mouseactionsmodel.h models/mouseactionsmodel.cpp
    models/recentfilesmodel.h models/recentfilesmodel.cpp
    models/subtitlesfoldersmodel.h models/subtitlesfoldersmodel.cpp
    models/tracksmodel.h models/tracksmodel.cpp
    mpv/mpvitem.h mpv/mpvitem.cpp
    mpv/mpvpreview.h mpv/mpvpreview.cpp
    mpv/mpvproperties.h
    mpv/seekablerangesmodel.h mpv/seekablerangesmodel.cpp
    mprisitem.h mprisitem.cpp
    thumbnailimageprovider.h thumbnailimageprovider.cpp
    worker.h worker.cpp
    ${ICONS_SRCS}
)

ecm_qt_declare_logging_category(flownexplayer
    HEADER "logging/_general.h"
    IDENTIFIER "FlownexPlayerGeneral"
    CATEGORY_NAME "org.kde.flownexplayer.general"
    DEFAULT_SEVERITY Info
)

qt_add_resources(flownexplayer animations
    FILES
        ../data/animations/192-flownexplayer-animation-sliding.png
)

qt_add_resources(flownexplayer flownex_icons
    PREFIX "/flownex-icons"
    BASE "../data/flownex-icons"
    FILES
        ../data/flownex-icons/chevron_down.svg
        ../data/flownex-icons/close.svg
        ../data/flownex-icons/fullscreen.svg
        ../data/flownex-icons/maximize.svg
        ../data/flownex-icons/minimize.svg
        ../data/flownex-icons/next.svg
        ../data/flownex-icons/open_video.svg
        ../data/flownex-icons/pause.svg
        ../data/flownex-icons/pin_down.svg
        ../data/flownex-icons/pin_left.svg
        ../data/flownex-icons/plus.svg
        ../data/flownex-icons/playlist_burger.svg
        ../data/flownex-icons/play.svg
        ../data/flownex-icons/previous.svg
        ../data/flownex-icons/settings_gear.svg
        ../data/flownex-icons/stop_video.svg
        ../data/flownex-icons/volume_mute.svg
        ../data/flownex-icons/volume.svg
)

qt_add_resources(flownexplayer app_icons
    PREFIX "/data/icons"
    BASE "../data/icons"
    FILES
        ../data/icons/sc-apps-flownexplayer.svg
        ../data/icons/16-apps-flownexplayer.png
        ../data/icons/22-apps-flownexplayer.png
        ../data/icons/32-apps-flownexplayer.png
        ../data/icons/44-apps-flownexplayer.png
        ../data/icons/48-apps-flownexplayer.png
        ../data/icons/64-apps-flownexplayer.png
        ../data/icons/128-apps-flownexplayer.png
        ../data/icons/150-apps-flownexplayer.png
        ../data/icons/256-apps-flownexplayer.png
        ../data/icons/310-apps-flownexplayer.png
        ../data/icons/512-apps-flownexplayer.png
)

qt6_add_shaders(flownexplayer
    URI org.kde.flownexplayer
    VERSION 1.0
    PREFIX
        "/"
    FILES
        shader/colorfill.frag
)

if (CMAKE_SYSTEM_NAME IN_LIST DBUS_PLATFORMS)
    qt_add_dbus_interface(flownexplayer_screensaver_inhibit_SRCS ../org.freedesktop.ScreenSaver.xml screensaverdbusinterface)
    target_sources(flownexplayer
        PRIVATE
        ${flownexplayer_screensaver_inhibit_SRCS}
    )
    target_include_directories(flownexplayer
        PRIVATE
            ${CMAKE_CURRENT_BINARY_DIR}
    )
endif()

add_subdirectory(Database)
add_subdirectory(Playlist)
add_subdirectory(Settings)
add_subdirectory(Transcript)
add_subdirectory(Utilities)
add_subdirectory(YouTube)
add_subdirectory(framedecoder)

set_source_files_properties(qml/Models.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/FlownexPlayerTheme.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/SystemTheme.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/ThemeResolver.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(flownexplayer
    URI org.kde.flownexplayer
    VERSION 1.0
    QML_FILES
        qml/Actions.qml
        qml/Footer.qml
        qml/Header.qml
        qml/HProgressBar.qml
        qml/FlownexPlayerTheme.qml
        qml/SystemTheme.qml
        qml/ThemeResolver.qml
        qml/MenuBarLoader.qml
        qml/MpvVideo.qml
        qml/Osd.qml
        qml/VolumeSlider.qml
        qml/Main.qml
        qml/Models.qml

        qml/FlownexPlayer/Components/AudioTracksMenu.qml
        qml/FlownexPlayer/Components/ColorPickerButton.qml
        qml/FlownexPlayer/Components/FlatButton.qml
        qml/FlownexPlayer/Components/FlatCheckBox.qml
        qml/FlownexPlayer/Components/ControlPanelWindow.qml
        qml/FlownexPlayer/Components/VerticalControlSlider.qml
        qml/FlownexPlayer/Components/FlatIconButton.qml
        qml/FlownexPlayer/Components/FlatMenu.qml
        qml/FlownexPlayer/Components/FlatMenuItem.qml
        qml/FlownexPlayer/Components/FlatMenuSeparator.qml
        qml/FlownexPlayer/Components/HamburgerMenu.qml
        qml/FlownexPlayer/Components/ImageAdjustmentSlider.qml
        qml/FlownexPlayer/Components/InputPopup.qml
        qml/FlownexPlayer/Components/LabelWithTooltip.qml
        qml/FlownexPlayer/Components/FlownexIcon.qml
        qml/FlownexPlayer/Components/ResizeablePage.qml
        qml/FlownexPlayer/Components/ResizeHandler.qml
        qml/FlownexPlayer/Components/SelectActionPopup.qml
        qml/FlownexPlayer/Components/SubtitlesFolders.qml
        qml/FlownexPlayer/Components/SubtitleTracksMenu.qml
        qml/FlownexPlayer/Components/ToolTipButton.qml

        qml/Menus/AudioMenu.qml
        qml/Menus/MpvContextMenu.qml
        qml/Menus/FileMenu.qml
        qml/Menus/HelpMenu.qml
        qml/Menus/PlaybackMenu.qml
        qml/Menus/SettingsMenu.qml
        qml/Menus/SubtitlesMenu.qml
        qml/Menus/VideoMenu.qml
        qml/Menus/ViewMenu.qml
        qml/Menus/Global/GlobalAudioMenu.qml
        qml/Menus/Global/GlobalFileMenu.qml
        qml/Menus/Global/GlobalHelpMenu.qml
        qml/Menus/Global/GlobalPlaybackMenu.qml
        qml/Menus/Global/GlobalSettingsMenu.qml
        qml/Menus/Global/GlobalSubtitlesMenu.qml
        qml/Menus/Global/GlobalVideoMenu.qml
        qml/Menus/Global/GlobalViewMenu.qml


    DEPENDENCIES
        org.kde.flownexplayer.playlist

    RESOURCES
        ${COMPILED_SHADERS}
)

target_include_directories(flownexplayer
    PRIVATE
        models
        mpv
        ${FFMPEG_INCLUDE_DIRS}
)

target_compile_definitions(flownexplayer PRIVATE $<$<CONFIG:Debug>:QT_QML_DEBUG>)

target_link_libraries(flownexplayer PRIVATE
    Qt6::Core
    Qt6::Core5Compat
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::ShaderTools

    KF6::ColorScheme
    KF6::ConfigCore
    KF6::ConfigGui
    KF6::CoreAddons
    KF6::FileMetaData
    KF6::I18n
    KF6::I18nQml
    KF6::IconThemes
    KF6::KIOWidgets
    KF6::Kirigami
    KF6::WindowSystem
    KF6::Crash

    KDAB::kdsingleapplication

    MpvQt::MpvQt

    FlownexPlayer::Database
    FlownexPlayer::FrameDecoder
    FlownexPlayer::Playlist
    FlownexPlayer::Settings
    FlownexPlayer::Transcript
    FlownexPlayer::Utilities
    FlownexPlayer::YouTube
)

if (CMAKE_SYSTEM_NAME IN_LIST DBUS_PLATFORMS)
    add_subdirectory(mpris)
    target_link_libraries(flownexplayer
        PRIVATE
            FlownexPlayer::Mpris
    )
endif()
install(TARGETS flownexplayer DESTINATION ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
