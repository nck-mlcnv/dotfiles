pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Ein Helfer-Prozess für alle Monitore. Werte sind null, solange sie nicht verfügbar sind.
Singleton {
    id: root

    property var values: ({})

    readonly property var cpu: values.cpu ?? null
    readonly property var gpu: values.gpu ?? null
    readonly property var ram: values.ram ?? null
    readonly property var disk: values.disk ?? null
    readonly property var temp: values.temp ?? null

    readonly property var cpuMhz: values.cpuMhz ?? null
    readonly property var gpuTemp: values.gpuTemp ?? null
    readonly property var nvmeTemp: values.nvmeTemp ?? null
    readonly property var uptime: values.uptime ?? null

    // Speicherwerte in Bytes.
    readonly property var vramUsed: values.vramUsed ?? null
    readonly property var vramTotal: values.vramTotal ?? null
    readonly property var memUsed: values.memUsed ?? null
    readonly property var memTotal: values.memTotal ?? null
    readonly property var swapUsed: values.swapUsed ?? null
    readonly property var swapTotal: values.swapTotal ?? null
    readonly property var diskUsed: values.diskUsed ?? null
    readonly property var diskFree: values.diskFree ?? null
    readonly property var diskTotal: values.diskTotal ?? null

    // Die letzten 24 Werte (48 s), der neueste zuletzt. Lebt hier, damit der Verlauf beim
    // Öffnen der Systemdetails schon da ist.
    property var cpuHistory: new Array(24).fill(null)
    property var gpuHistory: new Array(24).fill(null)

    function appended(history: var, value: var): var {
        return history.slice(1).concat([value ?? null]);
    }

    Process {
        id: helper

        command: [Quickshell.shellPath("scripts/system-stats.sh")]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const parsed = JSON.parse(line);
                root.values = parsed;
                root.cpuHistory = root.appended(root.cpuHistory, parsed.cpu);
                root.gpuHistory = root.appended(root.gpuHistory, parsed.gpu);
            }
        }

        onRunningChanged: {
            if (running)
                return;

            // Keine veralteten Zahlen stehen lassen.
            root.values = {};
            restartTimer.start();
        }
    }

    Timer {
        id: restartTimer

        interval: 5000
        onTriggered: helper.running = true
    }
}
