import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.common
import qs.services

BarPopup {
    id: root

    // Die Netz-Zeile, die gerade aufgeklappt ist.
    property WifiNetwork expandedNetwork: null

    cardWidth: 320
    keyboardExclusive: expandedNetwork !== null

    Component.onCompleted: {
        NetworkService.setScanning(true);
        NetworkService.refreshAddresses();
    }
    Component.onDestruction: NetworkService.setScanning(false)

    Connections {
        target: NetworkService

        // Das verbundene Netz wandert nach oben, seine Zeile verschwindet.
        function onActiveNetworkChanged() {
            if (root.expandedNetwork !== null && root.expandedNetwork === NetworkService.activeNetwork)
                root.expandedNetwork = null;
        }
    }

    PopupHeader {
        title: "Netzwerk"

        Row {
            spacing: 10

            ThemedText {
                anchors.verticalCenter: parent.verticalCenter
                text: "WLAN"
                font.pixelSize: 11
                color: Theme.muted
            }

            PopupSwitch {
                checked: NetworkService.wifiEnabled
                onToggled: NetworkService.toggleWifi()
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 14
        visible: NetworkService.wifiEnabled

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            PopupSectionTitle {
                Layout.bottomMargin: 4
                text: "Verbunden"
            }

            ThemedText {
                Layout.leftMargin: 10
                Layout.preferredHeight: 36
                verticalAlignment: Text.AlignVCenter
                text: "Mit keinem Netz verbunden"
                font.pixelSize: 12
                color: Theme.muted
                visible: NetworkService.activeNetwork === null
            }

            NetworkConnectedRow {
                icon: NetworkService.activeNetwork ? NetworkService.signalIcon(NetworkService.activeNetwork) : "wifi"
                title: NetworkService.activeNetwork?.name ?? ""
                status: NetworkService.statusText(NetworkService.wifiAddress)
                canDisconnect: true
                visible: NetworkService.activeNetwork !== null
                onDisconnectRequested: NetworkService.activeNetwork.disconnect()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            PopupSectionTitle {
                Layout.bottomMargin: 4
                text: "Verfügbare Netze"
            }

            ThemedText {
                Layout.leftMargin: 10
                Layout.preferredHeight: 36
                verticalAlignment: Text.AlignVCenter
                text: "Suche nach Netzen …"
                font.pixelSize: 12
                color: Theme.muted
                visible: NetworkService.availableNetworks.length === 0
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 300)
                contentHeight: networkList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                visible: NetworkService.availableNetworks.length > 0

                ColumnLayout {
                    id: networkList

                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: ScriptModel {
                            values: NetworkService.availableNetworks
                        }

                        delegate: WifiNetworkRow {
                            popup: root
                        }
                    }
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: wifiOff.implicitHeight + 36
        visible: !NetworkService.wifiEnabled

        Column {
            id: wifiOff

            anchors.centerIn: parent
            spacing: 10

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "wifi-off"
                size: 24
                color: Theme.inactive
            }

            ThemedText {
                text: "WLAN ist ausgeschaltet"
                font.pixelSize: 12
                color: Theme.muted
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        visible: NetworkService.wiredDevice !== null

        PopupSectionTitle {
            Layout.bottomMargin: 4
            text: "Kabel"
        }

        NetworkConnectedRow {
            icon: "network"
            title: "Ethernet"
            status: NetworkService.statusText(NetworkService.wiredAddress)
            visible: NetworkService.wiredConnected
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            Layout.leftMargin: 10
            Layout.rightMargin: 10
            spacing: 10
            visible: !NetworkService.wiredConnected

            Icon {
                name: "network"
                color: Theme.inactive
            }

            ThemedText {
                Layout.fillWidth: true
                text: "Ethernet"
                font.pixelSize: 12
            }

            ThemedText {
                text: NetworkService.wiredDevice?.hasLink ? "Nicht verbunden" : "Kein Kabel"
                font.pixelSize: 11
                color: Theme.muted
            }
        }
    }

    PopupDivider {}

    PopupFooter {
        icon: "sliders-horizontal"
        label: "Netzwerkeinstellungen"
        onClicked: {
            Quickshell.execDetached(["nm-connection-editor"]);
            root.closeRequested();
        }
    }
}
