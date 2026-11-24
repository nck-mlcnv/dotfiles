import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services

// Unten mittig auf dem aktiven Monitor. Nimmt keine Eingaben an.
PanelWindow {
    id: root

    readonly property var notice: Notices.current
    readonly property bool isOsd: notice.type === "osd"

    // Platz im Fenster für den Schatten (bis 0 12px 32px).
    readonly property int shadowSide: 32
    readonly property int shadowTop: 20
    readonly property int shadowBottom: 44

    screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: Notices.showing

    anchors.bottom: true
    margins.bottom: 64 - shadowBottom
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notice"

    implicitWidth: card.width + 2 * shadowSide
    implicitHeight: card.height + shadowTop + shadowBottom
    color: "transparent"

    mask: Region {}

    RectangularShadow {
        anchors.fill: card
        offset.y: root.isOsd ? 12 : 8
        blur: root.isOsd ? 32 : 24
        radius: root.isOsd ? 10 : 8
        color: Qt.rgba(0, 0, 0, root.isOsd ? 0.5 : 0.4)
    }

    Item {
        id: card

        x: root.shadowSide
        y: root.shadowTop
        width: root.isOsd ? osd.implicitWidth : toast.implicitWidth
        height: root.isOsd ? osd.implicitHeight : toast.implicitHeight

        OsdCard {
            id: osd

            anchors.fill: parent
            notice: root.notice
            visible: root.isOsd
        }

        ToastCard {
            id: toast

            anchors.fill: parent
            notice: root.notice
            visible: !root.isOsd
        }
    }
}
