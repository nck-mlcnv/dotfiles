import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.common
import qs.services

Item {
    id: root

    required property BluetoothDevice modelData

    Layout.fillWidth: true
    implicitHeight: 48

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 4
        }
        spacing: 10

        Icon {
            name: BluetoothService.iconName(root.modelData)
            size: 16
            color: root.modelData.connected ? Theme.text : Theme.muted
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            ThemedText {
                Layout.fillWidth: true
                text: root.modelData.name
                font.pixelSize: 12
                font.weight: Font.Bold
                elide: Text.ElideRight
            }

            Row {
                spacing: 6

                Spinner {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 11
                    color: Theme.muted
                    visible: BluetoothService.isBusy(root.modelData)
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    radius: 3
                    color: Theme.accent
                    visible: root.modelData.connected && !BluetoothService.isBusy(root.modelData)
                }

                ThemedText {
                    text: BluetoothService.statusText(root.modelData)
                    font.pixelSize: 11
                    color: Theme.muted
                }
            }
        }

        PopupSmallButton {
            label: BluetoothService.actionLabel(root.modelData)
            enabled: !BluetoothService.isBusy(root.modelData)
            onClicked: BluetoothService.runAction(root.modelData)
        }
    }
}
