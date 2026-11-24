import QtQuick
import QtQuick.Layouts
import qs.common

Rectangle {
    id: root

    required property string icon
    required property string label
    property bool showChevron: true
    property string trailingText: ""

    signal clicked

    Layout.fillWidth: true
    implicitHeight: 32
    radius: 6
    color: enabled && mouse.containsMouse ? Theme.surface : "transparent"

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
            color: root.enabled ? Theme.text : Theme.muted
        }

        ThemedText {
            text: root.trailingText
            font.pixelSize: 11
            color: Theme.muted
            visible: root.trailingText !== ""
        }

        Icon {
            name: "chevron-right"
            color: Theme.muted
            visible: root.showChevron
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
