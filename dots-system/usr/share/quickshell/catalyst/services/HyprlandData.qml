pragma Singleton
pragma ComponentBehavior: Bound

import qs
import QtQuick
import Quickshell
import Quickshell.Hyprland

/**
 * Hyprland's JSON data for clients, monitors and layers, in the shape
 * `hyprctl -j` returns it. Only what Quickshell's own Hyprland objects
 * don't track live is here: window geometry and flags, monitor reserved
 * areas, transforms and special workspaces, and layers. Workspaces,
 * titles, focus, fullscreen and the active workspace per monitor are read
 * straight from Quickshell (Hyprland.workspaces, HyprlandToplevel,
 * HyprlandMonitor.activeWorkspace, HyprlandWorkspace.hasFullscreen).
 * No processes are started.
 */
Singleton {
    id: root
    property var windowList: []
    property var addresses: []
    property var windowByAddress: ({})
    property var monitors: []
    property var layers: ({})

    function biggestWindowForWorkspace(workspaceId) {
        const windowsInThisWorkspace = root.windowList.filter(w => w.workspace.id == workspaceId);
        return windowsInThisWorkspace.reduce((maxWin, win) => {
            const maxArea = (maxWin?.size?.[0] ?? 0) * (maxWin?.size?.[1] ?? 0);
            const winArea = (win?.size?.[0] ?? 0) * (win?.size?.[1] ?? 0);
            return winArea > maxArea ? win : maxWin;
        }, null);
    }

    // Internals

    // Only events that change window geometry, window flags or a monitor's
    // special workspace trigger a refresh. Focus and title changes don't:
    // Quickshell tracks those itself. Refreshes are coalesced, since
    // Hyprland sends most events twice (as v1 and v2).
    readonly property var eventScopes: ({
        "openwindow": ["clients"],
        "closewindow": ["clients"],
        "movewindow": ["clients"],
        "movewindowv2": ["clients"],
        "fullscreen": ["clients"],
        "changefloatingmode": ["clients"],
        "togglegroup": ["clients"],
        "moveintogroup": ["clients"],
        "moveoutofgroup": ["clients"],
        "activespecial": ["monitors"],
        "activespecialv2": ["monitors"],
        // Tracked by Quickshell, or not used here
        "windowtitle": [],
        "windowtitlev2": [],
        "activewindow": [],
        "activewindowv2": [],
        "pin": [],
        "minimized": [],
        "urgent": [],
        "workspace": [],
        "workspacev2": [],
        "focusedmon": [],
        "focusedmonv2": [],
        "createworkspace": [],
        "createworkspacev2": [],
        "destroyworkspace": [],
        "destroyworkspacev2": [],
        "renameworkspace": [],
        "moveworkspace": [],
        "moveworkspacev2": [],
        "activelayout": [],
        "submap": [],
        "screencast": [],
        "bell": [],
        "lockgroups": [],
        "ignoregrouplock": [],
        // Layers are only read by the region selector, which refreshes them when it opens.
        // Every shell popup opens a layer, so refreshing on these would be wasted.
        "openlayer": [],
        "closelayer": [],
    })
    readonly property list<string> allScopes: ["clients", "monitors"]
    property var pendingScopes: ({})

    function requestUpdate(scopes) {
        if (scopes.length === 0) return;
        let pending = Object.assign({}, root.pendingScopes);
        for (const scope of scopes) pending[scope] = true;
        root.pendingScopes = pending;
        if (!coalesceTimer.running) coalesceTimer.start();
    }

    Component.onCompleted: {
        Hyprland.refreshToplevels();
        Hyprland.refreshMonitors();
    }

    Timer {
        id: coalesceTimer
        interval: 50
        repeat: false
        onTriggered: {
            const pending = root.pendingScopes;
            root.pendingScopes = ({});
            if (pending["clients"]) Hyprland.refreshToplevels();
            if (pending["monitors"]) Hyprland.refreshMonitors();
        }
    }

    // Panels that draw window geometry get fresh data when they open
    Connections {
        target: GlobalStates
        function onOverviewOpenChanged() {
            if (GlobalStates.overviewOpen) root.requestUpdate(root.allScopes);
        }
        function onRegionSelectorOpenChanged() {
            if (!GlobalStates.regionSelectorOpen) return;
            root.requestUpdate(root.allScopes);
            root.updateLayers();
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            // Unknown events (monitor hotplug, config reload, ...) refresh everything
            root.requestUpdate(root.eventScopes[event.name] ?? root.allScopes);
        }
    }

    // A refresh updates lastIpcObject on many objects in one go. These
    // bindings fire once per object, so the public lists are rebuilt once
    // per batch with Qt.callLater.
    readonly property var rawClients: Hyprland.toplevels.values.map(t => t.lastIpcObject)
    readonly property var rawMonitors: Hyprland.monitors.values.map(m => m.lastIpcObject)
    onRawClientsChanged: Qt.callLater(root.rebuildClients)
    onRawMonitorsChanged: Qt.callLater(root.rebuildMonitors)

    // Objects Quickshell created from an event have an empty lastIpcObject
    // until the next refresh; leave them out until then.
    function rebuildClients() {
        root.windowList = root.rawClients.filter(win => win?.address);
        let tempWinByAddress = {};
        for (var i = 0; i < root.windowList.length; ++i) {
            var win = root.windowList[i];
            tempWinByAddress[win.address] = win;
        }
        root.windowByAddress = tempWinByAddress;
        root.addresses = root.windowList.map(win => win.address);
    }

    function rebuildMonitors() {
        // Sorted by id: some consumers index this list by monitor id, as hyprctl orders it
        root.monitors = root.rawMonitors.filter(m => m?.name !== undefined).sort((a, b) => a.id - b.id);
    }

    // Quickshell has no layer objects, so ask Hyprland directly
    function updateLayers() {
        HyprlandIpc.requestJson("layers", layers => {
            if (layers) root.layers = layers;
        });
    }
}
