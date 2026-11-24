import QtQuick
import qs.common

Rectangle {
    id: root

    required property string icon
    property bool checked: false
    property color iconColor: checked ? Theme.text : Theme.muted
    property int iconSize: 15

    signal clicked

    implicitWidth: 28
    implicitHeight: 28
    radius: 6
    color: checked || mouse.containsMouse ? Theme.surface : "transparent"

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.iconColor
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
