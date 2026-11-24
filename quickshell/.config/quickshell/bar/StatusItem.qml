import QtQuick
import Quickshell
import qs.common

Item {
    id: root

    required property string icon
    required property string label
    required property var value
    property string unit: "%"

    // Die Systemdetails sind offen: gedämpfte Farben heller, keine Tooltips darüber.
    property bool open: false

    // Zeilen des Tooltips als [Beschriftung, Wert].
    property var details: []

    readonly property bool available: value !== null
    readonly property bool high: available && value >= 70
    readonly property bool critical: available && value >= 90

    // Zeigerposition in der Zeile der Gruppe, NaN wenn er nicht über der Gruppe ist. Die Gruppe
    // hat nur eine Hover-Fläche, übereinanderliegende bleiben sonst nach einem Klick hängen.
    property real pointerX: NaN

    // Reicht bis zur Mitte der Abstände, damit zwischen den Werten keine toten Stellen sind.
    readonly property bool pointerInside: pointerX >= x - 9 && pointerX < x + width + 9

    property bool detailsVisible: false

    implicitWidth: content.implicitWidth
    implicitHeight: Theme.barHeight

    Row {
        id: content

        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            color: {
                if (!root.available)
                    return Theme.inactive;
                if (root.high)
                    return Theme.accent;
                return root.open ? Theme.subtle : Theme.muted;
            }
        }

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.pixelSize: 12
            color: root.open ? Theme.subtle : Theme.muted
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            // Platz für zwei Ziffern reservieren, damit die Gruppe bei 9 → 10 % nicht springt.
            implicitWidth: Math.max(valueText.implicitWidth, reserved.implicitWidth)
            implicitHeight: valueText.implicitHeight

            ThemedText {
                id: reserved

                visible: false
                text: "00%"
                font: valueText.font
            }

            // Ragt über den Wert hinaus, damit beim Überschreiten von 90 nichts verrutscht.
            Rectangle {
                anchors {
                    verticalCenter: valueText.verticalCenter
                    left: valueText.left
                    right: valueText.right
                    leftMargin: -4
                    rightMargin: -4
                }
                height: 18
                radius: 9
                color: Theme.accent
                visible: root.critical
            }

            ThemedText {
                id: valueText

                text: root.available ? `${root.value}${root.unit}` : "n/a"
                font.pixelSize: 12
                font.weight: Font.Bold
                color: {
                    if (root.critical)
                        return Theme.onAccent;
                    if (root.high)
                        return Theme.accent;
                    return root.available ? Theme.text : Theme.muted;
                }
            }
        }
    }

    onOpenChanged: detailsVisible = false
    onPointerInsideChanged: {
        if (!pointerInside)
            detailsVisible = false;
    }

    Timer {
        interval: 300
        running: root.pointerInside && !root.detailsVisible && !root.open
        onTriggered: root.detailsVisible = true
    }

    LazyLoader {
        active: root.detailsVisible

        StatusTooltip {
            target: root
            rows: root.details
        }
    }
}
