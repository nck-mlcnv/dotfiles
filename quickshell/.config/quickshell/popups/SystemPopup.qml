import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.common
import qs.services

BarPopup {
    id: root

    property var processes: []

    readonly property string swapText: {
        if (SystemStats.swapTotal === null || SystemStats.swapUsed === null)
            return "Swap n/a";
        if (SystemStats.swapTotal === 0)
            return "Swap aus";
        return `Swap ${Math.round(SystemStats.swapUsed / SystemStats.swapTotal * 100)} %`;
    }

    cardWidth: 360

    // Läuft nur, solange das Popup offen ist.
    Process {
        command: [Quickshell.shellPath("scripts/top-processes.sh")]
        running: true

        stdout: SplitParser {
            onRead: line => root.processes = JSON.parse(line)
        }
    }

    PopupHeader {
        title: "System"
        controlsMargin: 10

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: "aktualisiert alle 2 s"
            font.pixelSize: 11
            color: Theme.muted
        }
    }

    GridLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
        columns: 2
        columnSpacing: 16
        rowSpacing: 16
        uniformCellWidths: true

        SystemMetric {
            label: "CPU"
            value: SystemStats.cpu
            history: SystemStats.cpuHistory
            leftText: Format.celsius(SystemStats.temp)
            rightText: Format.gigahertz(SystemStats.cpuMhz)
        }

        SystemMetric {
            label: "GPU"
            value: SystemStats.gpu
            history: SystemStats.gpuHistory
            leftText: Format.celsius(SystemStats.gpuTemp)
            rightText: `VRAM ${Format.size(SystemStats.vramUsed)}`
        }

        SystemMetric {
            label: "RAM"
            value: SystemStats.ram
            leftText: Format.shortUsage(SystemStats.memUsed, SystemStats.memTotal)
            rightText: root.swapText
        }

        SystemMetric {
            label: "DISK"
            value: SystemStats.disk
            leftText: "/"
            rightText: Format.usage(SystemStats.diskUsed, SystemStats.diskTotal)
        }
    }

    PopupDivider {}

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        ProcessTableRow {
            heading: true
            name: "Top-Prozesse"
            cpu: "CPU"
            memory: "RAM"
        }

        Repeater {
            // Immer drei Zeilen, damit die Karte nicht springt, solange noch nichts gemessen ist.
            model: 3

            ProcessTableRow {
                required property int index

                readonly property var process: root.processes[index] ?? null

                name: process?.name ?? ""
                cpu: process ? `${process.cpu}%` : ""
                memory: process ? Format.compactSize(process.rss) : ""
            }
        }
    }

    PopupDivider {}

    PopupFooter {
        icon: "activity"
        label: "Systemmonitor öffnen"
        onClicked: {
            Quickshell.execDetached(["foot", "btop"]);
            root.closeRequested();
        }
    }
}
