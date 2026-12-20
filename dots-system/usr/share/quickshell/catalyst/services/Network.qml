pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Networking
import QtQuick
import qs.services.network

/**
 * Network service backed by Quickshell.Networking (NetworkManager over D-Bus).
 * Everything here is property bindings; nothing is polled and no processes run.
 */
Singleton {
    id: root

    readonly property list<var> devices: Networking.devices.values
    readonly property WifiDevice wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property WiredDevice wiredDevice: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null

    readonly property bool ethernet: wiredDevice !== null
    readonly property bool wifi: wifiStatus === "connected"
    readonly property bool wifiEnabled: Networking.wifiEnabled && Networking.wifiHardwareEnabled

    // Scanning runs while the Wi-Fi dialog is open; the progress bar shows until the first results arrive
    readonly property bool wifiScanning: (wifiDevice?.scannerEnabled ?? false) && wifiNetworks.length === 0
    property WifiAccessPoint wifiConnectTarget: null
    readonly property bool wifiConnecting: wifiConnectTarget !== null

    readonly property list<WifiAccessPoint> wifiNetworks: accessPoints.instances.filter(ap => ap.ssid.length > 0)
    readonly property WifiAccessPoint active: wifiNetworks.find(n => n.active) ?? null
    readonly property list<var> friendlyWifiNetworks: [...wifiNetworks].sort((a, b) => {
        if (a.active && !b.active)
            return -1;
        if (!a.active && b.active)
            return 1;
        return b.strength - a.strength;
    })

    readonly property string wifiStatus: {
        if (!root.wifiEnabled)
            return "disabled";
        const state = root.wifiDevice?.state ?? ConnectionState.Disconnected;
        if (state === ConnectionState.Connecting)
            return "connecting";
        if (state === ConnectionState.Connected)
            return Networking.connectivity === NetworkConnectivity.Limited ? "limited" : "connected";
        return "disconnected";
    }

    readonly property string networkName: {
        if (root.active)
            return root.active.ssid;
        return root.wiredDevice?.network?.name ?? "";
    }
    readonly property int networkStrength: root.active?.strength ?? 0

    readonly property string materialSymbol: root.ethernet
        ? "lan"
        : (root.wifiEnabled && root.wifiStatus === "connected")
            ? (
                root.networkStrength > 83 ? "signal_wifi_4_bar" :
                root.networkStrength > 67 ? "network_wifi" :
                root.networkStrength > 50 ? "network_wifi_3_bar" :
                root.networkStrength > 33 ? "network_wifi_2_bar" :
                root.networkStrength > 17 ? "network_wifi_1_bar" :
                "signal_wifi_0_bar"
            )
            : (root.wifiStatus === "connecting")
                ? "signal_wifi_statusbar_not_connected"
                : (root.wifiStatus === "disconnected")
                    ? "wifi_find"
                    : (root.wifiStatus === "disabled")
                        ? "signal_wifi_off"
                        : "signal_wifi_bad"

    // Control
    function enableWifi(enabled = true): void {
        Networking.wifiEnabled = enabled;
    }

    function toggleWifi(): void {
        enableWifi(!Networking.wifiEnabled);
    }

    function rescanWifi(): void {
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = true;
    }

    function stopWifiScan(): void {
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = false;
    }

    function connectToWifiNetwork(accessPoint: WifiAccessPoint): void {
        accessPoint.askingPassword = false;
        root.wifiConnectTarget = accessPoint;
        // Uses saved settings if there are any; asks for a password (NoSecrets) otherwise
        accessPoint.network.connect();
    }

    function disconnectWifiNetwork(): void {
        root.active?.network.disconnect();
    }

    function changePassword(accessPoint: WifiAccessPoint, password: string): void {
        accessPoint.askingPassword = false;
        root.wifiConnectTarget = accessPoint;
        accessPoint.network.connectWithPsk(password);
    }

    Variants {
        id: accessPoints
        model: root.wifiDevice?.networks.values ?? []

        WifiAccessPoint {
            id: accessPoint
            onConnectionFinished: {
                if (root.wifiConnectTarget === accessPoint)
                    root.wifiConnectTarget = null;
            }
        }
    }
}
