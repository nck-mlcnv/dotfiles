import QtQuick
import qs.common
import qs.services

BarButton {
    id: root

    Icon {
        anchors.centerIn: parent
        name: BluetoothService.enabled ? "bluetooth" : "bluetooth-off"
        color: BluetoothService.enabled ? Theme.text : Theme.inactive
    }
}
