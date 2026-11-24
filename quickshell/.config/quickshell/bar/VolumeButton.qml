import QtQuick
import qs.common
import qs.services

BarButton {
    id: root

    readonly property bool silent: Audio.sink === null || Audio.isMuted(Audio.sink)

    implicitWidth: content.implicitWidth + 16

    Row {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.silent ? "volume-x" : "volume-2"
            color: root.silent ? Theme.inactive : Theme.text
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            // Platz für zwei Ziffern reservieren, damit die Leiste bei 9 → 10 % nicht springt.
            implicitWidth: Math.max(valueText.implicitWidth, reserved.implicitWidth)
            implicitHeight: valueText.implicitHeight

            ThemedText {
                id: reserved

                visible: false
                text: "00%"
                font: valueText.font
            }

            ThemedText {
                id: valueText

                text: Audio.label(Audio.sink)
                font.pixelSize: 12
                font.weight: Font.Bold
                color: root.silent ? Theme.muted : Theme.text
            }
        }
    }
}
