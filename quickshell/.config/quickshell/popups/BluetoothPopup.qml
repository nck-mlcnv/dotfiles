import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common
import qs.services

BarPopup {
    id: root

    cardWidth: 320

    // Eine laufende Suche kostet Funkzeit und hört sonst nicht von selbst auf.
    Component.onDestruction: BluetoothService.stopDiscovery()

    PopupHeader {
        title: "Bluetooth"

        PopupSwitch {
            checked: BluetoothService.enabled
            onToggled: BluetoothService.toggle()
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 14
        visible: BluetoothService.enabled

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
                text: "Kein Gerät verbunden"
                font.pixelSize: 12
                color: Theme.muted
                visible: BluetoothService.connected.length === 0
            }

            Repeater {
                model: ScriptModel {
                    values: BluetoothService.connected
                }

                delegate: BluetoothDeviceRow {}
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            visible: BluetoothService.paired.length > 0

            PopupSectionTitle {
                Layout.bottomMargin: 4
                text: "Gekoppelt"
            }

            Repeater {
                model: ScriptModel {
                    values: BluetoothService.paired
                }

                delegate: BluetoothDeviceRow {}
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            visible: BluetoothService.discovered.length > 0

            PopupSectionTitle {
                Layout.bottomMargin: 4
                text: "Gefunden"
            }

            // In belebter Umgebung findet die Suche viele Geräte, darum scrollbar.
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 200)
                contentHeight: discoveredList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: discoveredList

                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: ScriptModel {
                            values: BluetoothService.discovered
                        }

                        delegate: BluetoothDeviceRow {}
                    }
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: offState.implicitHeight + 36
        visible: !BluetoothService.enabled

        Column {
            id: offState

            anchors.centerIn: parent
            spacing: 10

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "bluetooth-off"
                size: 24
                color: Theme.inactive
            }

            ThemedText {
                text: "Bluetooth ist ausgeschaltet"
                font.pixelSize: 12
                color: Theme.muted
            }
        }
    }

    PopupDivider {}

    RowLayout {
        Layout.fillWidth: true
        spacing: 4

        PopupFooter {
            icon: "refresh-cw"
            label: BluetoothService.discovering ? "Suche beenden" : "Nach Geräten suchen"
            showChevron: false
            enabled: BluetoothService.enabled
            onClicked: BluetoothService.toggleDiscovery()
        }

        PopupIconButton {
            icon: "sliders-horizontal"
            implicitWidth: 32
            implicitHeight: 32
            onClicked: {
                Quickshell.execDetached(["blueman-manager"]);
                root.closeRequested();
            }
        }
    }
}
