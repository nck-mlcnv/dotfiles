pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool discovering: adapter?.discovering ?? false

    readonly property var devices: adapter?.devices.values ?? []
    readonly property var connected: devices.filter(device => device.connected)
    readonly property var paired: devices.filter(device => !device.connected && isPaired(device))
    readonly property var discovered: devices.filter(device => !device.connected && !isPaired(device) && hasName(device))

    function isPaired(device: BluetoothDevice): bool {
        return device.paired || device.bonded;
    }

    // Ohne eigenen Namen setzt BlueZ die Adresse mit Bindestrichen ein.
    function hasName(device: BluetoothDevice): bool {
        return device.name !== "" && device.name !== device.address.replace(/:/g, "-");
    }

    function toggle() {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }

    function toggleDiscovery() {
        if (adapter)
            adapter.discovering = !adapter.discovering;
    }

    function stopDiscovery() {
        if (adapter?.discovering)
            adapter.discovering = false;
    }

    function isBusy(device: BluetoothDevice): bool {
        return device.pairing || device.state === BluetoothDeviceState.Connecting || device.state === BluetoothDeviceState.Disconnecting;
    }

    function actionLabel(device: BluetoothDevice): string {
        if (device.connected)
            return "Trennen";
        return isPaired(device) ? "Verbinden" : "Koppeln";
    }

    function runAction(device: BluetoothDevice) {
        if (device.connected) {
            device.disconnect();
        } else if (isPaired(device)) {
            device.connect();
        } else {
            // Sonst verbindet sich das Gerät später nicht von selbst wieder.
            device.trusted = true;
            device.pair();
        }
    }

    function statusText(device: BluetoothDevice): string {
        if (device.pairing)
            return "Kopple …";
        if (device.state === BluetoothDeviceState.Connecting)
            return "Verbinde …";
        if (device.state === BluetoothDeviceState.Disconnecting)
            return "Trenne …";
        if (device.connected)
            return device.batteryAvailable ? `Verbunden · Akku ${Math.round(device.battery * 100)} %` : "Verbunden";
        return isPaired(device) ? "Nicht verbunden" : "Nicht gekoppelt";
    }

    // Für Meldungen: "Kopfhörer", "Tastatur", "Maus", sonst der Gerätename.
    function kindLabel(device: BluetoothDevice): string {
        return {
            "headphones": "Kopfhörer",
            "keyboard": "Tastatur",
            "mouse": "Maus"
        }[iconName(device)] ?? device.name;
    }

    function batteryDetail(device: BluetoothDevice): string {
        return device.batteryAvailable ? `Akku ${Math.round(device.battery * 100)} %` : device.name;
    }

    function iconName(device: BluetoothDevice): string {
        if (device.icon.includes("keyboard"))
            return "keyboard";
        if (device.icon.includes("mouse"))
            return "mouse";
        return device.icon.startsWith("audio") ? "headphones" : "bluetooth";
    }
}
