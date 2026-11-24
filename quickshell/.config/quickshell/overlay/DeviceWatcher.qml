import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services

// Erzeugt die Geräte-Toasts. Gemeldet werden nur Änderungen, nicht der Zustand beim Start.
Scope {
    id: root

    // Geräte und Netze tauchen nach dem Start nach und nach auf.
    property bool armed: false

    property var knownBluetooth: ({})
    property real lastBluetoothEvent: 0
    property string lastSink: ""
    property string lastWifi: ""
    property bool lastWired: false

    property bool diskWarned: false
    property bool heatWarned: false
    property int hotSamples: 0

    function checkBluetooth() {
        const known = {};
        for (const device of BluetoothService.connected) {
            const info = {
                kind: BluetoothService.kindLabel(device),
                icon: BluetoothService.iconName(device)
            };
            known[device.address] = info;
            if (!root.knownBluetooth[device.address] && armed) {
                lastBluetoothEvent = Date.now();
                Notices.showToast({
                    icon: info.icon,
                    title: `${info.kind} verbunden`,
                    device: device
                });
            }
        }

        for (const address in root.knownBluetooth) {
            if (known[address] || !armed)
                continue;

            lastBluetoothEvent = Date.now();
            const info = root.knownBluetooth[address];
            Notices.showToast({
                icon: info.icon,
                neutral: true,
                title: `${info.kind} getrennt`
            });
        }
        knownBluetooth = known;
    }

    function checkOutput() {
        const sink = Audio.sink;
        if (!sink || !Audio.isHardware(sink) || sink.name === lastSink)
            return;

        lastSink = sink.name;
        // Beim Verbinden und Trennen von Kopfhörern reicht deren eigene Meldung.
        if (armed && Date.now() - lastBluetoothEvent > 5000) {
            Notices.showToast({
                icon: Audio.deviceIcon(sink),
                title: "Audioausgabe",
                detail: Audio.displayName(sink)
            });
        }
    }

    function checkWifi() {
        const name = NetworkService.activeNetwork?.name ?? "";
        if (name === lastWifi)
            return;

        const previous = lastWifi;
        lastWifi = name;
        if (!armed)
            return;

        if (name !== "") {
            Notices.showToast({
                icon: "wifi",
                title: `${name} verbunden`
            });
        } else {
            Notices.showToast({
                icon: "wifi-off",
                neutral: true,
                title: "Verbindung getrennt",
                detail: previous
            });
        }
    }

    function checkWired() {
        const connected = NetworkService.wiredConnected;
        if (connected === lastWired)
            return;

        lastWired = connected;
        if (!armed)
            return;

        if (connected) {
            Notices.showToast({
                icon: "network",
                title: "Kabel verbunden",
                detail: NetworkService.wiredAddress
            });
        } else {
            Notices.showToast({
                icon: "network",
                neutral: true,
                title: "Kabel getrennt"
            });
        }
    }

    function reportMount(event: var) {
        if (!armed)
            return;

        if (event.action !== "mount") {
            Notices.showToast({
                icon: "check",
                neutral: true,
                title: "USB-Stick kann entfernt werden"
            });
            return;
        }

        // Ohne Bezeichnung heißt der Ordner wie die UUID, die sagt niemandem etwas.
        const hasLabel = !/^([0-9a-f]{4}-[0-9a-f]{4}|[0-9a-f]{16}|[0-9a-f-]{32,36})$/i.test(event.name);
        const details = hasLabel ? [event.name] : [];
        if (event.size !== null)
            details.push(Format.size(event.size));

        Notices.showToast({
            icon: "usb",
            title: "USB-Stick eingehängt",
            detail: details.join(" · ")
        });
    }

    function checkWarnings() {
        const disk = SystemStats.disk;
        if (disk !== null && disk < 95)
            diskWarned = false;
        if (armed && disk !== null && disk >= 95 && !diskWarned) {
            diskWarned = true;
            Notices.showToast({
                icon: "hard-drive",
                warning: true,
                title: "Speicherplatz knapp",
                detail: `/ zu ${disk} % belegt`
            });
        }

        // Kurze Spitzen sind bei Ryzen normal, erst nach drei Messungen (6 s) warnen.
        const temp = SystemStats.temp;
        hotSamples = temp !== null && temp >= 90 ? hotSamples + 1 : 0;
        if (temp !== null && temp < 80)
            heatWarned = false;
        if (armed && hotSamples >= 3 && !heatWarned) {
            heatWarned = true;
            Notices.showToast({
                icon: "thermometer",
                warning: true,
                title: "CPU sehr heiß",
                detail: `${temp} °C`
            });
        }
    }

    Connections {
        target: BluetoothService

        function onConnectedChanged() {
            root.checkBluetooth();
        }
    }

    Connections {
        target: Audio

        function onSinkChanged() {
            root.checkOutput();
        }
    }

    Connections {
        target: NetworkService

        function onActiveNetworkChanged() {
            wifiSettle.restart();
        }

        function onWiredConnectedChanged() {
            wiredSettle.restart();
        }
    }

    Connections {
        target: SystemStats

        function onValuesChanged() {
            root.checkWarnings();
        }
    }

    // Von Hyprland nach SUPER + P (hypr/.config/hypr/monitors/init.lua):
    // qs ipc call monitors toggled <true = abgeschaltet> "<Namen>"
    IpcHandler {
        target: "monitors"

        function toggled(off: bool, names: string): void {
            Notices.showToast({
                icon: "monitor",
                neutral: off,
                title: off ? "Bildschirm abgeschaltet" : "Bildschirm eingeschaltet",
                detail: names
            });
        }
    }

    Process {
        id: mountWatcher

        command: [Quickshell.shellPath("scripts/watch-mounts.sh")]
        running: true

        stdout: SplitParser {
            onRead: line => root.reportMount(JSON.parse(line))
        }

        onRunningChanged: {
            if (!running)
                mountRestart.start();
        }
    }

    Timer {
        id: mountRestart

        interval: 5000
        onTriggered: mountWatcher.running = true
    }

    // Beim Roaming ist kurz kein Netz aktiv, das soll keine Meldung auslösen.
    Timer {
        id: wifiSettle

        interval: 1000
        onTriggered: root.checkWifi()
    }

    // Gibt der Abfrage der IP-Adresse Zeit.
    Timer {
        id: wiredSettle

        interval: 500
        onTriggered: root.checkWired()
    }

    Timer {
        interval: 5000
        running: true
        onTriggered: {
            root.checkBluetooth();
            root.checkOutput();
            root.checkWifi();
            root.checkWired();
            root.armed = true;
            root.checkWarnings();
        }
    }
}
