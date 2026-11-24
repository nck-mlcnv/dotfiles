import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services

// Toasts oben rechts unter der Leiste. Klickbar sind nur die Karten selbst.
PanelWindow {
    id: root

    // Platz für den Schatten. Rechts reichen die 6 px bis zum Bildschirmrand.
    readonly property int shadowSide: 32
    readonly property int shadowTop: 20
    readonly property int shadowBottom: 44

    screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: NotificationService.toasts.length > 0

    anchors.top: true
    anchors.right: true
    margins.top: 40 - shadowTop
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"

    implicitWidth: stack.width + shadowSide + 6
    implicitHeight: stack.implicitHeight + shadowTop + shadowBottom
    color: "transparent"

    mask: Region {
        item: stack
    }

    Column {
        id: stack

        x: root.shadowSide
        y: root.shadowTop
        width: 360
        spacing: 8

        Repeater {
            model: ScriptModel {
                values: NotificationService.toasts
            }

            NotificationToastCard {}
        }
    }
}
