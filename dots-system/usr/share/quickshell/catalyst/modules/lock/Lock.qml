pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Hyprland

LockScreen {
    id: root

    // Monitor name -> workspace id to restore on unlock (set when locking)
    property var savedWorkspaces: ({})

    Timer {
        id: restoreTimer
        interval: 150
        repeat: false
        onTriggered: {
            let dispatchers = [];
            for (const monitor of Hyprland.monitors.values) {
                const wsId = root.savedWorkspaces[monitor.name];
                if (wsId === undefined)
                    continue;
                dispatchers.push(`hl.dsp.focus({monitor="${monitor.name}"})`);
                dispatchers.push(`hl.dsp.focus({workspace=${wsId}})`);
            }
            HyprlandIpc.dispatchBatch(dispatchers);
        }
    }

    lockSurface: LockSurface {
        context: root.context
    }

    // One ordered batch each for lock and unlock, so the per-monitor focus changes don't race
    Connections {
        target: GlobalStates
        function onScreenLockedChanged() {
            if (!GlobalStates.screenLocked) {
                restoreTimer.start();
                return;
            }
            // Lock: save each monitor's workspace and move it to an empty temporary one
            let saved = {};
            let dispatchers = [];
            for (const monitor of Hyprland.monitors.values) {
                const wsId = monitor.activeWorkspace?.id;
                // Skip only this monitor, so one monitor without a workspace doesn't leave the others' windows in place
                if (wsId === undefined)
                    continue;
                saved[monitor.name] = wsId;
                dispatchers.push(`hl.dsp.focus({monitor="${monitor.name}"})`);
                dispatchers.push(`hl.dsp.focus({workspace=${2147483647 - wsId}})`);
            }
            root.savedWorkspaces = saved;
            HyprlandIpc.dispatchBatch(dispatchers);
        }
    }
}
