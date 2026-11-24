import QtQuick
import qs.common
import qs.services

BarButton {
    id: root

    readonly property real pointerX: hovered ? mouseX - items.x : NaN

    implicitWidth: items.implicitWidth + 20

    Row {
        id: items

        anchors.centerIn: parent
        spacing: 18

        StatusItem {
            icon: "cpu"
            label: "CPU"
            value: SystemStats.cpu
            open: root.open
            pointerX: root.pointerX
            details: [["Takt", Format.gigahertz(SystemStats.cpuMhz)], ["Temperatur", Format.celsius(SystemStats.temp)]]
        }

        StatusItem {
            icon: "gpu"
            label: "GPU"
            value: SystemStats.gpu
            open: root.open
            pointerX: root.pointerX
            details: [["VRAM", Format.usage(SystemStats.vramUsed, SystemStats.vramTotal)], ["Temperatur", Format.celsius(SystemStats.gpuTemp)]]
        }

        StatusItem {
            icon: "memory-stick"
            label: "RAM"
            value: SystemStats.ram
            open: root.open
            pointerX: root.pointerX
            details: [["Belegt", Format.usage(SystemStats.memUsed, SystemStats.memTotal)], ["Swap", SystemStats.swapTotal === 0 ? "keiner" : Format.usage(SystemStats.swapUsed, SystemStats.swapTotal)]]
        }

        StatusItem {
            icon: "hard-drive"
            label: "DISK"
            value: SystemStats.disk
            open: root.open
            pointerX: root.pointerX
            details: [["/", Format.usage(SystemStats.diskUsed, SystemStats.diskTotal)], ["Frei", Format.size(SystemStats.diskFree)]]
        }

        StatusItem {
            icon: "thermometer"
            label: "TEMP"
            value: SystemStats.temp
            unit: "°C"
            open: root.open
            pointerX: root.pointerX
            details: [["CPU", Format.celsius(SystemStats.temp)], ["GPU", Format.celsius(SystemStats.gpuTemp)], ["NVMe", Format.celsius(SystemStats.nvmeTemp)]]
        }
    }
}
