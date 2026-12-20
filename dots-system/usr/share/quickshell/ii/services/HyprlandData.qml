pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

/**
 * Provides access to some Hyprland data not available in Quickshell.Hyprland.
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
    // hyprctl query once instead of five queries per event.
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
        "openlayer": ["layers"],
        "closelayer": ["layers"],
        // Events that change nothing this service tracks
        "activelayout": [],
        "submap": [],
        "screencast": [],
        "bell": [],
        "lockgroups": [],
        "ignoregrouplock": [],
    })
    readonly property list<string> allScopes: ["clients", "workspaces", "monitors", "layers"]
    property var pendingScopes: ({})

    function requestUpdate(scopes) {
        if (scopes.length === 0) return;
        let pending = Object.assign({}, root.pendingScopes);
        for (const scope of scopes) pending[scope] = true;
        root.pendingScopes = pending;
        if (!coalesceTimer.running) coalesceTimer.start();
    }

    // Starts a query, or marks it to run again if it is already running so
    // that an event arriving mid-query is not lost.
    function runQuery(proc) {
        if (proc.running) proc.rerun = true;
        else proc.running = true;
    }

    function updateWindowList() {
        runQuery(getClients);
    }

    function updateLayers() {
        runQuery(getLayers);
    }

    function updateMonitors() {
        runQuery(getMonitors);
    }

    function updateWorkspaces() {
        runQuery(getWorkspaces);
        runQuery(getActiveWorkspace);
    }

    function updateAll() {
        updateWindowList();
        updateMonitors();
        updateLayers();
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
            if (pending["layers"]) root.updateLayers();
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            // Unknown events (monitor hotplug, config reload, ...) refresh everything
            root.requestUpdate(root.eventScopes[event.name] ?? root.allScopes);
        }
    }

    component HyprctlQuery: Process {
        id: query
        property bool rerun: false
        onExited: {
            if (query.rerun) {
                query.rerun = false;
                query.running = true;
            }
        }
    }

    HyprctlQuery {
        id: getClients
        command: ["/usr/bin/hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            id: clientsCollector
            onStreamFinished: {
                root.windowList = JSON.parse(clientsCollector.text)
                let tempWinByAddress = {};
                for (var i = 0; i < root.windowList.length; ++i) {
                    var win = root.windowList[i];
                    tempWinByAddress[win.address] = win;
                }
                root.windowByAddress = tempWinByAddress;
                root.addresses = root.windowList.map(win => win.address);
            }
        }
    }

    HyprctlQuery {
        id: getMonitors
        command: ["/usr/bin/hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            id: monitorsCollector
            onStreamFinished: {
                root.monitors = JSON.parse(monitorsCollector.text);
            }
        }
    }

    HyprctlQuery {
        id: getLayers
        command: ["/usr/bin/hyprctl", "layers", "-j"]
        stdout: StdioCollector {
            id: layersCollector
            onStreamFinished: {
                root.layers = JSON.parse(layersCollector.text);
            }
        }
    }

    HyprctlQuery {
        id: getWorkspaces
        command: ["/usr/bin/hyprctl", "workspaces", "-j"]
        stdout: StdioCollector {
            id: workspacesCollector
            onStreamFinished: {
                var rawWorkspaces = JSON.parse(workspacesCollector.text);
                // Filter out invalid workspace ids (e.g. lock-screen temp workspace 2147483647 - N)
                root.workspaces = rawWorkspaces.filter(ws => ws.id >= 1 && ws.id <= 100);
                let tempWorkspaceById = {};
                for (var i = 0; i < root.workspaces.length; ++i) {
                    var ws = root.workspaces[i];
                    tempWorkspaceById[ws.id] = ws;
                }
                root.workspaceById = tempWorkspaceById;
                root.workspaceIds = root.workspaces.map(ws => ws.id);
            }
        }
    }

    HyprctlQuery {
        id: getActiveWorkspace
        command: ["/usr/bin/hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector {
            id: activeWorkspaceCollector
            onStreamFinished: {
                root.activeWorkspace = JSON.parse(activeWorkspaceCollector.text);
            }
        }
    }
}
