import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
pragma Singleton
pragma ComponentBehavior: Bound

/**
 * Handles EasyEffects active state and presets.
 */
Singleton {
    id: root

    property bool available: false
    property bool active: false

    function fetchAvailability() {
        fetchAvailabilityProc.running = true
    }

    function fetchActiveState() {
        fetchActiveStateProc.running = true
    }

    function disable() {
        root.active = false
        Quickshell.execDetached(["/usr/bin/pkill", "/usr/bin/easyeffects"])
    }

    function enable() {
        root.active = true
        Quickshell.execDetached(["/usr/bin/easyeffects", "--hide-window", "--service-mode"])
    }

    function toggle() {
        if (root.active) {
            root.disable()
        } else {
            root.enable()
        }
    }

    Process {
        id: fetchAvailabilityProc
        running: true
        command: ["/usr/bin/test", "-x", "/usr/bin/easyeffects"]
        onExited: (exitCode, exitStatus) => {
            root.available = exitCode === 0
        }
    }

    Process {
        id: fetchActiveStateProc
        running: true
        command: ["/usr/bin/pidof", "/usr/bin/easyeffects"]
        onExited: (exitCode, exitStatus) => {
            root.active = exitCode === 0
        }
    }
}
