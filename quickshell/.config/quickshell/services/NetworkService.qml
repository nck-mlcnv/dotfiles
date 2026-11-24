pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property WifiDevice wifiDevice: devices.find(device => device.type === DeviceType.Wifi) ?? null

    // Bei mehreren Anschlüssen zählt der verbundene.
    readonly property WiredDevice wiredDevice: {
        const wired = devices.filter(device => device.type === DeviceType.Wired);
        return wired.find(device => device.connected) ?? wired[0] ?? null;
    }

    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wiredConnected: wiredDevice?.connected ?? false

    readonly property var networks: wifiDevice?.networks.values ?? []
    readonly property WifiNetwork activeNetwork: networks.find(network => network.connected) ?? null

    // Nach Stufe statt nach exaktem Signal, sonst springen die Zeilen bei jedem Scan.
    readonly property var availableNetworks: networks.filter(network => !network.connected).sort((a, b) => signalLevel(b) - signalLevel(a) || a.name.localeCompare(b.name))

    readonly property string wifiAddress: wifiLookup.address
    readonly property string wiredAddress: wiredLookup.address

    onActiveNetworkChanged: refreshAddresses()
    onWiredConnectedChanged: refreshAddresses()

    function signalLevel(network: WifiNetwork): int {
        if (network.signalStrength >= 0.66)
            return 3;
        return network.signalStrength >= 0.33 ? 2 : 1;
    }

    function signalIcon(network: WifiNetwork): string {
        return ["wifi-low", "wifi-high", "wifi"][signalLevel(network) - 1];
    }

    function isPsk(network: WifiNetwork): bool {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }

    function isOpen(network: WifiNetwork): bool {
        return [WifiSecurityType.Open, WifiSecurityType.Owe, WifiSecurityType.Unknown].includes(network.security);
    }

    function securityLabel(network: WifiNetwork): string {
        switch (network.security) {
        case WifiSecurityType.Wpa2Eap:
            return "WPA2-Enterprise";
        case WifiSecurityType.WpaEap:
            return "WPA-Enterprise";
        case WifiSecurityType.Wpa3SuiteB192:
            return "WPA3-Enterprise";
        case WifiSecurityType.Leap:
            return "LEAP";
        default:
            return "WEP";
        }
    }

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    // Unbekannte Netze meldet Quickshell nur, solange der Scanner läuft.
    function setScanning(enabled: bool) {
        if (wifiDevice)
            wifiDevice.scannerEnabled = enabled;
    }

    function refreshAddresses() {
        wifiLookup.refresh();
        wiredLookup.refresh();
    }

    function statusText(address: string): string {
        return address === "" ? "Verbunden" : `Verbunden · ${address}`;
    }

    // Die IP-Adresse liefert Quickshell.Networking nicht.
    component AddressLookup: Process {
        id: lookup

        required property string device
        property string address: ""

        function refresh() {
            if (device !== "" && !running)
                running = true;
        }

        command: ["nmcli", "-g", "IP4.ADDRESS", "device", "show", device]

        stdout: StdioCollector {
            onStreamFinished: lookup.address = text.trim().split(/[\s|]/)[0].split("/")[0]
        }
    }

    AddressLookup {
        id: wifiLookup

        device: root.wifiDevice?.name ?? ""
    }

    AddressLookup {
        id: wiredLookup

        device: root.wiredDevice?.name ?? ""
    }
}
