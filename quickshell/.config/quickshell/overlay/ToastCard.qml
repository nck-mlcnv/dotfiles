import QtQuick
import qs.common
import qs.services

Rectangle {
    id: root

    required property var notice

    // Bei Bluetooth-Geräten live, der Akkustand kommt oft erst kurz nach dem Verbinden.
    readonly property string detail: notice.device ? BluetoothService.batteryDetail(notice.device) : notice.detail ?? ""

    implicitWidth: content.implicitWidth + 24
    implicitHeight: 44
    radius: 8
    color: Qt.alpha(Theme.bar, 0.96)
    border.width: 1
    border.color: notice.warning ? Theme.accent : Theme.border

    Row {
        id: content

        anchors {
            left: parent.left
            leftMargin: 9
            verticalCenter: parent.verticalCenter
        }
        spacing: 10

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            radius: 6
            color: Theme.surface

            Icon {
                anchors.centerIn: parent
                name: root.notice.icon
                color: {
                    if (root.notice.warning)
                        return Theme.accent;
                    return root.notice.neutral ? Theme.muted : Theme.text;
                }
            }
        }

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.notice.title ?? ""
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.detail
            font.pixelSize: 12
            color: Theme.subtle
            visible: root.detail !== ""
        }
    }
}
