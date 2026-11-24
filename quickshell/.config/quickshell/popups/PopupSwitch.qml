import QtQuick
import qs.common

Rectangle {
    id: root

    property bool checked: false

    signal toggled

    implicitWidth: 36
    implicitHeight: 20
    radius: 10
    color: checked ? Theme.accent : Theme.active

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 2 : 2
        width: 16
        height: 16
        radius: 8
        color: root.checked ? Theme.onAccent : Theme.muted
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
