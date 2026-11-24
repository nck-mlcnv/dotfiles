import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.common

// Gemeinsamer Rahmen aller Popups: Karte unter der Leiste, schließt bei Klick außerhalb und Esc.
PopupWindow {
    id: root

    required property var bar

    property int cardWidth: 320
    // Abstand der Karte zum rechten Leistenrand.
    property int rightOffset: 6

    // Für Texteingaben: Nur das Popup kommt in die Grab-Liste, die Tastatur landet also hier.
    property bool keyboardExclusive: false

    property alias spacing: column.spacing

    default property alias content: column.data

    // Platz im Fenster für den Schatten (0 12px 32px).
    readonly property int shadowSide: 32
    readonly property int shadowBottom: 44
    // Die Karte sitzt 6 px unter der Leiste, das Fenster beginnt direkt an deren Unterkante.
    readonly property int gapToBar: 6

    signal closeRequested

    anchor.window: bar
    anchor.adjustment: PopupAdjustment.None
    anchor.rect.x: bar.width - rightOffset - cardWidth - shadowSide
    anchor.rect.y: bar.height

    implicitWidth: shadowSide + cardWidth + Math.min(shadowSide, rightOffset)
    implicitHeight: gapToBar + card.height + shadowBottom
    color: "transparent"
    visible: true

    // Nur die Karte nimmt Eingaben an, der Schattenbereich lässt sie durch.
    mask: Region {
        item: card
    }

    HyprlandFocusGrab {
        active: true
        // Die Leiste gehört dazu, damit ein Klick auf einen anderen Button direkt umschaltet.
        windows: root.keyboardExclusive ? [root] : [root, root.bar]
        onCleared: root.closeRequested()
    }

    RectangularShadow {
        anchors.fill: card
        offset.y: 12
        blur: 32
        radius: card.radius
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    Rectangle {
        id: card

        x: root.shadowSide
        y: root.gapToBar
        width: root.cardWidth
        height: column.implicitHeight + 22
        radius: 8
        color: Theme.bar
        border.width: 1
        border.color: Theme.border
        focus: true

        Keys.onEscapePressed: root.closeRequested()

        ColumnLayout {
            id: column

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 11
            }
            spacing: 14
        }
    }
}
