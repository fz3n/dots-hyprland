import qs
import qs.services
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.modules.catalyst.onScreenDisplay

OsdValueIndicator {
    id: root
    readonly property var focusedScreen: GlobalStates.focusedScreen
    property var brightnessMonitor: Brightness.getMonitorForScreen(focusedScreen)

    icon: Hyprsunset.temperatureActive ? "routine" : "light_mode"
    rotateIcon: true
    scaleIcon: true
    name: "Brightness"
    value: root.brightnessMonitor?.brightness ?? 50
}
