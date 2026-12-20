pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

/**
 * Requests over Hyprland's request socket, the same socket hyprctl uses,
 * without starting a hyprctl process.
 *
 * Hyprland answers each request and then closes the connection, which
 * Quickshell would log as a PeerClosedError. So each request closes its own
 * socket as soon as the reply is complete: valid JSON for "j/" requests,
 * the first data for anything else.
 */
Singleton {
    id: root

    // Sends one request. callback(reply), if given, gets the reply text.
    function request(command: string, callback: var): void {
        requestComponent.createObject(root, {
            "command": command,
            "callback": callback ?? null
        });
    }

    // Sends a "j/..." request. callback(object) gets the parsed reply, or null.
    function requestJson(command: string, callback: var): void {
        root.request(`j/${command}`, text => {
            let parsed = null;
            try {
                parsed = JSON.parse(text);
            } catch (e) {
                console.warn(`[HyprlandIpc] "${command}" did not return JSON: ${text.trim()}`);
            }
            callback(parsed);
        });
    }

    // Runs dispatchers in order as one batch, so they cannot race each other.
    function dispatchBatch(dispatchers: list<string>): void {
        if (dispatchers.length === 0)
            return;
        root.request("[[BATCH]]" + dispatchers.map(d => `dispatch ${d}`).join(";"), null);
    }

    Component {
        id: requestComponent

        Socket {
            id: socket
            required property string command
            property var callback: null
            property string response: ""
            property bool finished: false
            readonly property bool expectsJson: command.startsWith("j/")

            function finish() {
                if (socket.finished)
                    return;
                socket.finished = true;
                socket.connected = false;
                if (socket.callback)
                    socket.callback(socket.response);
                socket.destroy();
            }

            path: Hyprland.requestSocketPath
            parser: SplitParser {
                splitMarker: ""
                onRead: data => {
                    socket.response += data;
                    if (socket.expectsJson) {
                        try {
                            JSON.parse(socket.response);
                        } catch (e) {
                            return; // Partial reply; wait for more
                        }
                    }
                    socket.finish();
                }
            }

            onConnectedChanged: {
                if (connected) {
                    write(command);
                    flush();
                } else if (!finished) {
                    console.warn(`[HyprlandIpc] No complete reply for "${command}"`);
                    finish();
                }
            }
            onError: error => {
                if (finished)
                    return;
                console.warn(`[HyprlandIpc] Socket error for "${command}": ${error}`);
                finish();
            }

            Component.onCompleted: connected = true
        }
    }
}
