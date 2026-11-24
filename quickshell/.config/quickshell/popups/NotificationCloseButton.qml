import QtQuick
import qs.common

Rectangle {
    id: root

    readonly property alias hovered: mouse.containsMouse

    signal clicked

    implicitWidth: 22
    implicitHeight: 22
    radius: 4
    color: hovered ? Theme.surface : "transparent"

    Icon {
        anchors.centerIn: parent
        name: "x"
        size: 13
        color: Theme.muted
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
