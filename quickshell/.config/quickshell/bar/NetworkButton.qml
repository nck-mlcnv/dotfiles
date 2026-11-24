import QtQuick
import qs.common
import qs.services

BarButton {
    id: root

    readonly property bool online: NetworkService.wiredConnected || NetworkService.activeNetwork !== null

    Icon {
        anchors.centerIn: parent
        name: {
            // Mit Kabel läuft der Verkehr über Ethernet, auch wenn WLAN zusätzlich verbunden ist.
            if (NetworkService.wiredConnected)
                return "network";
            return NetworkService.activeNetwork ? NetworkService.signalIcon(NetworkService.activeNetwork) : "wifi-off";
        }
        color: root.online ? Theme.text : Theme.inactive
    }
}
