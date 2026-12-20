import QtQuick
import Quickshell.Networking

/**
 * Wraps a Quickshell.Networking WifiNetwork with the bits of UI state the
 * Wi-Fi dialog needs (whether it is asking for a password).
 */
QtObject {
    id: root
    required property WifiNetwork modelData
    readonly property WifiNetwork network: modelData

    readonly property string ssid: network?.name ?? ""
    readonly property int strength: Math.round((network?.signalStrength ?? 0) * 100)
    readonly property bool active: network?.connected ?? false
    readonly property bool known: network?.known ?? false
    readonly property bool isSecure: {
        const security = network?.security ?? WifiSecurityType.Open;
        return security !== WifiSecurityType.Open && security !== WifiSecurityType.Owe;
    }

    property bool askingPassword: false

    signal connectionFinished()

    property Connections networkConnections: Connections {
        target: root.network
        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets)
                root.askingPassword = true;
            root.connectionFinished();
        }
        function onConnectedChanged() {
            if (root.network.connected) {
                root.askingPassword = false;
                root.connectionFinished();
            }
        }
    }
}
