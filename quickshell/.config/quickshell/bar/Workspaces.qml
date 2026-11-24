import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common

Row {
    id: root

    required property var screen

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    property int wheelDelta: 0

    // hyprland.lua läuft im Lua-Modus, Dispatcher daher als hl.dsp.*.
    function focusWorkspace(selector: string) {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "${selector}" })`);
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onWheel: event => {
            // Sammeln, damit Touchpads und hochauflösende Räder nicht bei jedem kleinen Schritt blättern.
            root.wheelDelta += event.angleDelta.y;
            if (Math.abs(root.wheelDelta) < 120)
                return;

            root.focusWorkspace(root.wheelDelta > 0 ? "m-1" : "m+1");
            root.wheelDelta = 0;
        }
    }

    Repeater {
        // ScriptModel erzeugt nur neue Zellen, die vorhandenen behalten ihren Hover-Zustand.
        model: ScriptModel {
            // Reguläre Workspaces dieses Monitors (Spezial- und benannte haben id < 0),
            // und davon nur belegte oder der gerade aktive.
            values: Hyprland.workspaces.values.filter(ws => ws.id > 0 && ws.monitor === root.monitor && (ws.active || ws.toplevels.values.length > 0))
        }

        delegate: Rectangle {
            id: cell

            required property HyprlandWorkspace modelData

            readonly property bool isActive: modelData?.active ?? false
            readonly property bool isUrgent: !isActive && (modelData?.urgent ?? false)

            width: 32
            height: Theme.barHeight
            color: isActive || mouse.containsMouse ? Theme.surface : "transparent"

            ThemedText {
                anchors.centerIn: parent
                text: cell.modelData?.id ?? ""
                font.pixelSize: 13
                font.weight: cell.isActive ? Font.Bold : Font.Normal
                color: cell.isActive ? Theme.accent : Theme.text
            }

            // Aktiv: 2 px Akzent-Linie unten.
            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 2
                color: Theme.accent
                visible: cell.isActive
            }

            // Dringend: 1 px Akzent-Rahmen.
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Theme.accent
                visible: cell.isUrgent
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    // Bei gesetztem workspace_back_and_forth würde der Klick sonst zurückspringen.
                    if (!cell.isActive)
                        root.focusWorkspace(String(cell.modelData.id));
                }
            }
        }
    }
}

