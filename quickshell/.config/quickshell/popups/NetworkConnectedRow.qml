import QtQuick
import QtQuick.Layouts
import qs.common

Item {
    id: root

    required property string icon
    required property string title
    required property string status
    property bool canDisconnect: false

    signal disconnectRequested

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
            name: root.icon
            size: 16
            color: Theme.text
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            ThemedText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 12
                font.weight: Font.Bold
                elide: Text.ElideRight
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: Theme.accent
                }

                ThemedText {
                    Layout.fillWidth: true
                    text: root.status
                    font.pixelSize: 11
                    color: Theme.muted
                    // Lange IP-Adressen sollen ganz sichtbar bleiben.
                    elide: Text.ElideLeft
                }
            }
        }

        PopupSmallButton {
            Layout.leftMargin: -4
            label: "Trennen"
            visible: root.canDisconnect
            onClicked: root.disconnectRequested()
        }
    }
}
