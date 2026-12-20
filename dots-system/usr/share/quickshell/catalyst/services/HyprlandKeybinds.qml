pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

/**
 * Hyprland keybinds for the cheatsheet, as `hyprctl binds -j` gives them, read over the
 * request socket. Only the cheatsheet uses this, so it's created when the cheatsheet opens.
 */
Singleton {
    id: root
    property var keybinds: []
    property var keybindCategories: []

    function fetch() {
        HyprlandIpc.requestJson("binds", binds => {
            if (!Array.isArray(binds)) {
                console.error("[HyprlandKeybinds] Could not read keybinds");
                return;
            }
            const groups = [];
            for (const bind of binds) {
                const description = bind.description ?? "";
                const group = description.substring(0, description.indexOf(":"));
                if (group.length > 0 && !groups.includes(group))
                    groups.push(group);
            }
            root.keybinds = binds;
            root.keybindCategories = groups;
        });
    }

    Component.onCompleted: fetch()

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name == "configreloaded")
                root.fetch();
        }
    }
}
