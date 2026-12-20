pragma Singleton
pragma ComponentBehavior: Bound

import qs
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

/**
 * Hyprland's JSON data (clients, workspaces, monitors, layers) in the shape
 * `hyprctl -j` returns it. Clients, workspaces and monitors come from the
 * lastIpcObject of Quickshell's own Hyprland objects; layers are queried over
 * Hyprland's request socket. No processes are started.
 */
Singleton {
    id: root
    property var windowList: []
    property var addresses: []
    property var windowByAddress: ({})
    property var workspaces: []
    property var workspaceIds: []
    property var workspaceById: ({})
    property var activeWorkspace: null
    property var monitors: []
    property var layers: ({})

    // Convenient stuff

    function toplevelsForWorkspace(workspace) {
        return ToplevelManager.toplevels.values.filter(toplevel => {
            const address = `0x${toplevel.HyprlandToplevel?.address}`;
            var win = HyprlandData.windowByAddress[address];
            return win?.workspace?.id === workspace;
        })
    }

    function hyprlandClientsForWorkspace(workspace) {
        return root.windowList.filter(win => win.workspace.id === workspace);
    }

    function clientForToplevel(toplevel) {
        if (!toplevel || !toplevel.HyprlandToplevel) {
            return null;
        }
        const address = `0x${toplevel?.HyprlandToplevel?.address}`;
        return root.windowByAddress[address];
    }

    // Internals

    // Refreshing is scoped by event type and coalesced: a burst of events
    // (Hyprland sends most of them twice, as v1 and v2) runs each needed
    // refresh once instead of five queries per event.
    readonly property var eventScopes: ({
        "openwindow": ["clients", "workspaces"],
        "closewindow": ["clients", "workspaces"],
        "movewindow": ["clients", "workspaces"],
        "movewindowv2": ["clients", "workspaces"],
        "windowtitle": ["clients"],
        "windowtitlev2": ["clients"],
        "activewindow": ["clients", "workspaces"],
        "activewindowv2": ["clients", "workspaces"],
        "fullscreen": ["clients", "workspaces"],
        "changefloatingmode": ["clients"],
        "pin": ["clients"],
        "minimized": ["clients"],
        "urgent": ["clients"],
        "togglegroup": ["clients"],
        "moveintogroup": ["clients"],
        "moveoutofgroup": ["clients"],
        "workspace": ["workspaces", "monitors"],
        "workspacev2": ["workspaces", "monitors"],
        "focusedmon": ["workspaces", "monitors"],
        "focusedmonv2": ["workspaces", "monitors"],
        "createworkspace": ["workspaces"],
        "createworkspacev2": ["workspaces"],
        "destroyworkspace": ["workspaces"],
        "destroyworkspacev2": ["workspaces"],
        "renameworkspace": ["workspaces"],
        "moveworkspace": ["workspaces", "monitors"],
        "moveworkspacev2": ["workspaces", "monitors"],
        "activespecial": ["workspaces", "monitors"],
        "activespecialv2": ["workspaces", "monitors"],
        // Layers are only read by the region selector, which refreshes them when it opens.
        // Every shell popup opens a layer, so refreshing on these would be wasted.
        "openlayer": [],
        "closelayer": [],
        // Events that change nothing this service tracks
        "activelayout": [],
        "submap": [],
        "screencast": [],
        "bell": [],
        "lockgroups": [],
        "ignoregrouplock": [],
    })
    readonly property list<string> allScopes: ["clients", "workspaces", "monitors"]
    property var pendingScopes: ({})

    function requestUpdate(scopes) {
        if (scopes.length === 0) return;
        let pending = Object.assign({}, root.pendingScopes);
        for (const scope of scopes) pending[scope] = true;
        root.pendingScopes = pending;
        if (!coalesceTimer.running) coalesceTimer.start();
    }

    function updateWindowList() {
        Hyprland.refreshToplevels();
    }

    function updateLayers() {
        if (layersSocket.connected) layersSocket.rerun = true;
        else layersSocket.connected = true;
    }

    function updateMonitors() {
        Hyprland.refreshMonitors();
    }

    function updateWorkspaces() {
        Hyprland.refreshWorkspaces();
    }

    function updateAll() {
        updateWindowList();
        updateMonitors();
        updateWorkspaces();
    }

    function biggestWindowForWorkspace(workspaceId) {
        const windowsInThisWorkspace = HyprlandData.windowList.filter(w => w.workspace.id == workspaceId);
        return windowsInThisWorkspace.reduce((maxWin, win) => {
            const maxArea = (maxWin?.size?.[0] ?? 0) * (maxWin?.size?.[1] ?? 0);
            const winArea = (win?.size?.[0] ?? 0) * (win?.size?.[1] ?? 0);
            return winArea > maxArea ? win : maxWin;
        }, null);
    }

    Component.onCompleted: {
        updateAll();
    }

    Timer {
        id: coalesceTimer
        interval: 50
        repeat: false
        onTriggered: {
            const pending = root.pendingScopes;
            root.pendingScopes = ({});
            if (pending["clients"]) root.updateWindowList();
            if (pending["workspaces"]) root.updateWorkspaces();
            if (pending["monitors"]) root.updateMonitors();
        }
    }

    Connections {
        target: GlobalStates
        function onRegionSelectorOpenChanged() {
            if (GlobalStates.regionSelectorOpen) root.updateLayers();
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
    readonly property var rawWorkspaces: Hyprland.workspaces.values.map(w => w.lastIpcObject)
    readonly property var rawMonitors: Hyprland.monitors.values.map(m => m.lastIpcObject)
    readonly property var rawActiveWorkspace: Hyprland.focusedWorkspace?.lastIpcObject ?? null
    onRawClientsChanged: Qt.callLater(root.rebuildClients)
    onRawWorkspacesChanged: Qt.callLater(root.rebuildWorkspaces)
    onRawMonitorsChanged: Qt.callLater(root.rebuildMonitors)
    onRawActiveWorkspaceChanged: Qt.callLater(root.rebuildActiveWorkspace)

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

    function rebuildWorkspaces() {
        // Filter out invalid workspace ids (e.g. lock-screen temp workspace 2147483647 - N)
        root.workspaces = root.rawWorkspaces.filter(ws => ws?.id >= 1 && ws?.id <= 100).sort((a, b) => a.id - b.id);
        let tempWorkspaceById = {};
        for (var i = 0; i < root.workspaces.length; ++i) {
            var ws = root.workspaces[i];
            tempWorkspaceById[ws.id] = ws;
        }
        root.workspaceById = tempWorkspaceById;
        root.workspaceIds = root.workspaces.map(ws => ws.id);
    }

    function rebuildMonitors() {
        // Sorted by id: some consumers index this list by monitor id, as hyprctl orders it
        root.monitors = root.rawMonitors.filter(m => m?.name !== undefined).sort((a, b) => a.id - b.id);
    }

    function rebuildActiveWorkspace() {
        const ws = root.rawActiveWorkspace;
        root.activeWorkspace = (ws && ws.id !== undefined) ? ws : null;
    }

    // Quickshell has no layer objects, so ask Hyprland's request socket
    // directly. Hyprland closes the connection right after answering, which
    // Quickshell would log as a PeerClosedError. So we close it ourselves as
    // soon as the reply parses as complete JSON.
    Socket {
        id: layersSocket
        property bool rerun: false
        property string response: ""
        property bool answered: false
        path: Hyprland.requestSocketPath
        parser: SplitParser {
            splitMarker: ""
            onRead: data => {
                layersSocket.response += data;
                let parsed;
                try {
                    parsed = JSON.parse(layersSocket.response);
                } catch (e) {
                    return; // Partial reply; wait for more
                }
                root.layers = parsed;
                layersSocket.answered = true;
                layersSocket.connected = false;
            }
        }
        onConnectedChanged: {
            if (connected) {
                response = "";
                answered = false;
                write("j/layers");
                flush();
                return;
            }
            if (!answered)
                console.warn("[HyprlandData] No complete layers reply from Hyprland");
            if (rerun) {
                rerun = false;
                connected = true;
            }
        }
    }
}
