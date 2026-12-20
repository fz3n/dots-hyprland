//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

// Remove two slashes below and adjust the value to change the UI scale
////@ pragma Env QT_SCALE_FACTOR=1

import qs.modules.common
import qs.services

import qs.modules.background
import qs.modules.bar
import qs.modules.cheatsheet
import qs.modules.lock
import qs.modules.mediaControls
import qs.modules.notificationPopup
import qs.modules.onScreenDisplay
import qs.modules.onScreenKeyboard
import qs.modules.overlay
import qs.modules.overview
import qs.modules.polkit
import qs.modules.regionSelector
import qs.modules.screenCorners
import qs.modules.sessionScreen
import qs.modules.sidebarRight
import qs.modules.wallpaperSelector

import QtQuick
import Quickshell

ShellRoot {
    id: root

    ReloadPopup {}

    Component.onCompleted: {
        MaterialThemeLoader.reapplyTheme()
        Hyprsunset.load()
        FirstRunExperience.load()
    }

    // Every panel, created once the config file has been read.
    LazyLoader {
        active: Config.ready
        component: Scope {
            Background {}
            Bar {}
            Cheatsheet {}
            Lock {}
            MediaControls {}
            NotificationPopup {}
            OnScreenDisplay {}
            OnScreenKeyboard {}
            Overlay {}
            Overview {}
            Polkit {}
            RegionSelector {}
            ScreenCorners {}
            SessionScreen {}
            SidebarRight {}
            WallpaperSelector {}
        }
    }
}
