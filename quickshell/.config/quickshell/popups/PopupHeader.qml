import QtQuick
import QtQuick.Layouts
import qs.common

Item {
    required property string title
    property int controlsMargin: 4

    default property alias controls: controlsRow.data

    Layout.fillWidth: true
    implicitHeight: 28

    ThemedText {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: parent.title
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Row {
        id: controlsRow

        anchors.right: parent.right
        anchors.rightMargin: parent.controlsMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
}
