import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common

PopupWindow {
    id: root

    required property Item target
    required property var rows

    anchor.item: target
    // Ziel ist die volle Leistenhöhe, so sitzt der Tooltip wie die Popups 6 px darunter.
    anchor.rect.y: target.height + 6
    anchor.rect.width: 1
    anchor.rect.height: 1

    // Mittig unter dem Wert, aber wie die Popups mindestens 6 px vom rechten Rand entfernt.
    anchor.onAnchoring: {
        const targetLeft = target.mapToItem(null, 0, 0).x;
        const centered = targetLeft + (target.width - width) / 2;
        const left = Math.min(centered, target.Window.width - width - 6);
        anchor.rect.x = Math.round(left - targetLeft);
    }

    implicitWidth: grid.implicitWidth + 20
    implicitHeight: grid.implicitHeight + 16
    color: "transparent"
    visible: true

    Rectangle {
        anchors.fill: parent
        color: Theme.bar
        border.width: 1
        border.color: Theme.border
        radius: 6

        GridLayout {
            id: grid

            anchors.centerIn: parent
            columns: 2
            columnSpacing: 16
            rowSpacing: 4

            Repeater {
                // Die Anzahl als Modell: Die Texte bleiben bei jeder Aktualisierung bestehen.
                model: root.rows.length * 2

                delegate: ThemedText {
                    required property int index

                    readonly property bool isLabel: index % 2 === 0

                    Layout.alignment: isLabel ? Qt.AlignLeft : Qt.AlignRight
                    text: root.rows[Math.floor(index / 2)][isLabel ? 0 : 1]
                    font.pixelSize: 12
                    font.weight: isLabel ? Font.Normal : Font.Bold
                    color: isLabel ? Theme.muted : Theme.text
                }
            }
        }
    }
}
