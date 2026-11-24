import QtQuick
import qs.common

Rectangle {
    id: root

    property bool open: false
    property color restColor: "transparent"
    readonly property alias hovered: mouse.containsMouse
    readonly property alias mouseX: mouse.mouseX

    signal clicked

    implicitWidth: 30
    implicitHeight: 28
    radius: 6
    color: {
        if (open)
            return Theme.active;
        return hovered ? Theme.surface : restColor;
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
