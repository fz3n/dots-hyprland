import QtQuick
import Quickshell

import qs.modules.common
import qs.modules.catalyst.background
import qs.modules.catalyst.bar
import qs.modules.catalyst.cheatsheet
import qs.modules.catalyst.lock
import qs.modules.catalyst.mediaControls
import qs.modules.catalyst.notificationPopup
import qs.modules.catalyst.onScreenDisplay
import qs.modules.catalyst.onScreenKeyboard
import qs.modules.catalyst.overview
import qs.modules.catalyst.polkit
import qs.modules.catalyst.regionSelector
import qs.modules.catalyst.screenCorners
import qs.modules.catalyst.sessionScreen
import qs.modules.catalyst.sidebarRight
import qs.modules.catalyst.overlay
import qs.modules.catalyst.wallpaperSelector

Scope {
    PanelLoader { component: Bar {} }
    PanelLoader { component: Background {} }
    PanelLoader { component: Cheatsheet {} }
    PanelLoader { component: Lock {} }
    PanelLoader { component: MediaControls {} }
    PanelLoader { component: NotificationPopup {} }
    PanelLoader { component: OnScreenDisplay {} }
    PanelLoader { component: OnScreenKeyboard {} }
    PanelLoader { component: Overlay {} }
    PanelLoader { component: Overview {} }
    PanelLoader { component: Polkit {} }
    PanelLoader { component: RegionSelector {} }
    PanelLoader { component: ScreenCorners {} }
    PanelLoader { component: SessionScreen {} }
    PanelLoader { component: SidebarRight {} }
    PanelLoader { component: WallpaperSelector {} }
}
