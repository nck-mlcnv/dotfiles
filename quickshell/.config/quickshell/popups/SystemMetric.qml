import QtQuick
import QtQuick.Layouts
import qs.common

ColumnLayout {
    id: root

    required property string label
    required property var value
    required property string leftText
    required property string rightText

    // Mit Verlauf (Liste von Prozentwerten) zeichnet die Kachel Balken, sonst eine Füllleiste.
    property var history: null

    Layout.fillWidth: true
    spacing: 8

    Item {
        Layout.fillWidth: true
        implicitHeight: valueText.implicitHeight

        ThemedText {
            anchors.baseline: valueText.baseline
            text: root.label
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.letterSpacing: 1.2
            color: Theme.muted
        }

        ThemedText {
            id: valueText

            anchors.right: parent.right
            text: root.value === null ? "n/a" : `${root.value}%`
            font.pixelSize: 13
            font.weight: Font.Bold
            color: {
                if (root.value === null)
                    return Theme.muted;
                return root.history !== null && root.value >= 70 ? Theme.accent : Theme.text;
            }
        }
    }

    Item {
        id: graph

        Layout.fillWidth: true
        implicitHeight: 28
        visible: root.history !== null

        Repeater {
            // Die Anzahl als Modell: Die Balken bleiben bei jeder Aktualisierung bestehen.
            model: root.history?.length ?? 0

            Rectangle {
                required property int index

                readonly property var sample: root.history[index]
                readonly property real step: graph.width / root.history.length

                x: Math.round(index * step + (step - 4) / 2)
                y: graph.height - height
                width: 4
                height: Math.max(2, Math.round((sample ?? 0) / 100 * graph.height))
                color: sample >= 70 ? Theme.accent : Theme.inactive
                visible: sample !== null
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 4
        radius: 2
        color: Theme.active
        visible: root.history === null

        Rectangle {
            width: parent.width * Math.min(root.value ?? 0, 100) / 100
            height: parent.height
            radius: 2
            color: Theme.muted
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 4

        ThemedText {
            Layout.fillWidth: true
            text: root.leftText
            font.pixelSize: 11
            elide: Text.ElideRight
            color: Theme.muted
        }

        ThemedText {
            text: root.rightText
            font.pixelSize: 11
            color: Theme.muted
        }
    }
}
