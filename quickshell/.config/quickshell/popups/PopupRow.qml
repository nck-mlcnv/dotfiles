import QtQuick
import QtQuick.Layouts
import qs.common

Rectangle {
    id: root

    required property string icon
    required property string label
    property bool selected: false

    signal clicked

    Layout.fillWidth: true
    implicitHeight: 36
    radius: 6
    color: selected || mouse.containsMouse ? Theme.surface : "transparent"

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 10
        }
        spacing: 10

        Icon {
            name: root.icon
            color: Theme.muted
        }

        ThemedText {
            Layout.fillWidth: true
            text: root.label
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Icon {
            name: "check"
            color: Theme.accent
            visible: root.selected
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
