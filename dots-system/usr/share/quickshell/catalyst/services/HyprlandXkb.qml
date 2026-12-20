pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

/**
 * Exposes the active Hyprland Xkb keyboard layout name and code for indicators.
 */
Singleton {
    id: root
    // You can read these
    property list<string> layoutCodes: []
    property var cachedLayoutCodes: ({})
    property string currentLayoutName: ""
    property string currentLayoutCode: ""
    // For the service
    readonly property string baseLayoutFilePath: "/usr/share/X11/xkb/rules/base.lst"
    property bool needsLayoutRefresh: false
    property bool baseListLoaded: false

    // Update the layout code according to the layout name (Hyprland gives the name not the code)
    onCurrentLayoutNameChanged: root.updateLayoutCode()
    function updateLayoutCode() {
        if (cachedLayoutCodes.hasOwnProperty(currentLayoutName)) {
            root.currentLayoutCode = cachedLayoutCodes[currentLayoutName];
        } else if (root.baseListLoaded) {
            root.lookUpLayoutCode();
        } else {
            baseList.path = root.baseLayoutFilePath; // onLoaded does the lookup
        }
    }

    // Find the layout code for the current layout name in base.lst
    function lookUpLayoutCode() {
        const targetDescription = root.currentLayoutName;
        const lines = baseList.text().split("\n");
        for (const line of lines) {
            const trimmed = line.trim();
            // Skip comment lines and empty lines
            if (!trimmed || trimmed.startsWith('!'))
                continue;

            // Match layout: (whitespace + ) key + whitespace + description
            const matchLayout = line.match(/^\s*(\S+)\s+(.+)$/);
            if (matchLayout && matchLayout[2] === targetDescription) {
                root.cachedLayoutCodes[matchLayout[2]] = matchLayout[1];
                root.currentLayoutCode = matchLayout[1];
                return;
            }

            // Match variant: (whitespace + ) variant + whitespace + key + whitespace + description
            const matchVariant = line.match(/^\s*(\S+)\s+(\S+)\s+(.+)$/);
            if (matchVariant && matchVariant[3] === targetDescription) {
                const complexLayout = matchVariant[2] + matchVariant[1];
                root.cachedLayoutCodes[matchVariant[3]] = complexLayout;
                root.currentLayoutCode = complexLayout;
                return;
            }
        }
    }

    // Read on the first lookup only
    FileView {
        id: baseList
        onLoaded: {
            root.baseListLoaded = true;
            root.lookUpLayoutCode();
        }
    }

    // Find out available layouts and current active layout. Only needed on init and config reload
    function fetchLayouts() {
        HyprlandIpc.requestJson("devices", devices => {
            const hyprlandKeyboard = devices?.keyboards?.find(kb => kb.main === true);
            if (!hyprlandKeyboard)
                return;
            root.layoutCodes = hyprlandKeyboard.layout.split(",");
            root.currentLayoutName = hyprlandKeyboard.active_keymap;
        });
    }
    Component.onCompleted: fetchLayouts()

    // Update the layout name when it changes
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout") {
                if (root.needsLayoutRefresh) {
                    root.needsLayoutRefresh = false;
                    root.fetchLayouts();
                }

                // If there's only one layout, the updated layout is always the same
                if (root.layoutCodes.length <= 1) return;

                // Update when layout might have changed
                const dataString = event.data;
                root.currentLayoutName = dataString.substring(dataString.indexOf(",") + 1);
            } else if (event.name == "configreloaded") {
                // Mark layout code list to be updated when config is reloaded
                root.needsLayoutRefresh = true;
            }
        }
    }
}
