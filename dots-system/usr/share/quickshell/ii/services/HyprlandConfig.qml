pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

import qs.modules.common
import qs.modules.common.functions

/**
 * Configs Hyprland
 */
Singleton {
    id: root
    
    signal reloaded()

    // The script writes the override file of the user running it:
    // $XDG_CONFIG_HOME/hypr/shellOverrides/main.lua, the same file hyprland.lua loads.
    // Keys and values are passed as separate arguments, never through a shell.
    readonly property string configuratorScriptPath: Quickshell.shellPath("scripts/hyprland/hyprconfigurator.py")

    function set(key: string, value: var) {
        root.setMany({ [key]: value });
    }

    function setMany(entries: var) {
        let args = [];
        for (let key in entries)
            args.push("--set", key, String(entries[key]));
        Quickshell.execDetached([root.configuratorScriptPath, ...args]);
    }

    function reset(key: string) {
        root.resetMany([key]);
    }

    function resetMany(keys: list<string>) {
        let args = [];
        for (let i = 0; i < keys.length; i++)
            args.push("--reset", keys[i]);
        Quickshell.execDetached([root.configuratorScriptPath, ...args]);
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name == "configreloaded") {
                root.reloaded()
            }
        }
    }
}
