import QtQuick
import qs.common
import qs.services

BarButton {
    id: root

    Icon {
        anchors.centerIn: parent
        name: NotificationService.doNotDisturb ? "bell-off" : "bell"
    }

    // Ungelesen-Punkt mit 2-px-Ring in Leistenfarbe.
    Rectangle {
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 3
            rightMargin: 5
        }
        width: 10
        height: 10
        radius: 5
        color: Theme.bar
        visible: NotificationService.hasUnread && !root.open

        Rectangle {
            anchors.centerIn: parent
            width: 6
            height: 6
            radius: 3
            color: Theme.accent
        }
    }
}
