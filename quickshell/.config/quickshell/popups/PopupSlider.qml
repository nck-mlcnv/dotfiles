import QtQuick
import QtQuick.Layouts
import qs.common

Item {
    id: root

    // 0 bis 1. Werte über 100 % bleiben am rechten Anschlag stehen.
    property real value: 0
    property bool dimmed: false

    readonly property real shownValue: Math.max(0, Math.min(1, mouse.pressed ? mouse.dragValue : value))
    readonly property real knobX: shownValue * (width - knob.width)

    signal moved(real value)

    Layout.fillWidth: true
    implicitHeight: 14

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: 2
        color: Theme.active
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: root.knobX + knob.width / 2
        height: 4
        radius: 2
        color: root.dimmed ? Theme.inactive : Theme.accent
    }

    Rectangle {
        id: knob

        anchors.verticalCenter: parent.verticalCenter
        x: root.knobX
        width: 14
        height: 14
        radius: 7
        color: Theme.text
    }

    MouseArea {
        id: mouse

        property real dragValue: 0

        function update() {
            const usable = root.width - knob.width;
            dragValue = Math.max(0, Math.min(1, (mouseX - knob.width / 2) / usable));
            root.moved(dragValue);
        }

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: update()
        onPositionChanged: update()
    }
}
