import QtQuick
import QtQuick.Layouts
import qs.common

RowLayout {
    id: root

    property string name: ""
    property string cpu: ""
    property string memory: ""
    property bool heading: false

    Layout.fillWidth: true
    Layout.leftMargin: 10
    Layout.rightMargin: 10
    Layout.preferredHeight: heading ? 20 : 30
    spacing: 12

    component Cell: ThemedText {
        property bool heading: false

        font.pixelSize: heading ? 11 : 12
        font.weight: heading ? Font.DemiBold : Font.Normal
        font.letterSpacing: heading ? 1.2 : 0
        font.capitalization: heading ? Font.AllUppercase : Font.MixedCase
    }

    Cell {
        heading: root.heading
        Layout.fillWidth: true
        text: root.name
        elide: Text.ElideRight
        color: root.heading ? Theme.muted : Theme.text
    }

    Cell {
        heading: root.heading
        Layout.preferredWidth: 44
        horizontalAlignment: Text.AlignRight
        text: root.cpu
        font.weight: root.heading ? Font.DemiBold : Font.Bold
        color: root.heading ? Theme.muted : Theme.text
    }

    Cell {
        heading: root.heading
        Layout.preferredWidth: 56
        horizontalAlignment: Text.AlignRight
        text: root.memory
        color: Theme.muted
    }
}
