import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.popups

PanelWindow {
    id: root

    required property var modelData

    // Name des offenen Popups, leer wenn keines offen ist. So ist immer nur eines offen.
    property string activePopup: ""

    function togglePopup(name: string) {
        activePopup = activePopup === name ? "" : name;
    }

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bar

    // Liegt unter den Workspace-Zellen: Deren Akzent-Linie überdeckt die Unterkante.
    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: Theme.border
    }

    // Während eines Popups kann auch die Leiste den Tastaturfokus bekommen (§5, Esc).
    Item {
        focus: true
        Keys.onEscapePressed: root.activePopup = ""
    }

    LazyLoader {
        active: root.activePopup === "volume"

        VolumePopup {
            bar: root
            onCloseRequested: root.activePopup = ""
        }
    }

    LazyLoader {
        active: root.activePopup === "bluetooth"

        BluetoothPopup {
            bar: root
            onCloseRequested: root.activePopup = ""
        }
    }

    LazyLoader {
        active: root.activePopup === "network"

        NetworkPopup {
            bar: root
            onCloseRequested: root.activePopup = ""
        }
    }

    LazyLoader {
        active: root.activePopup === "power"

        PowerPopup {
            bar: root
            onCloseRequested: root.activePopup = ""
        }
    }

    LazyLoader {
        active: root.activePopup === "calendar"

        CalendarPopup {
            bar: root
            // Karte mittig unter der Uhr.
            rightOffset: Math.round(root.width - contentArea.x - clock.x - clock.width / 2 - cardWidth / 2)
            onCloseRequested: root.activePopup = ""
        }
    }

    // Die Leiste gehört zum Fokusbereich der Popups, ein Klick auf einen Workspace schließt sie
    // deshalb nicht von selbst.
    Connections {
        target: Hyprland

        function onFocusedWorkspaceChanged() {
            root.activePopup = "";
        }
    }

    LazyLoader {
        active: root.activePopup === "notifications"

        NotificationCenter {
            bar: root
            onCloseRequested: root.activePopup = ""
        }
    }

    LazyLoader {
        active: root.activePopup === "system"

        SystemPopup {
            bar: root
            // Karte rechtsbündig unter der Status-Gruppe.
            rightOffset: Math.round(root.width - contentArea.x - rightRow.x - statusGroup.x - statusGroup.width)
            onCloseRequested: root.activePopup = ""
        }
    }

    // Liegt unter allen Buttons: Ein Klick auf eine freie Stelle der Leiste schließt das Popup.
    MouseArea {
        anchors.fill: parent
        enabled: root.activePopup !== ""
        onClicked: root.activePopup = ""
    }

    // Inhaltsbereich mit dem Padding aus der Spec (links 12, rechts 6).
    Item {
        id: contentArea

        anchors {
            fill: parent
            leftMargin: 12
            rightMargin: 6
        }

        Workspaces {
            anchors.left: parent.left
            screen: root.screen
        }

        Clock {
            id: clock

            anchors.centerIn: parent
            open: root.activePopup === "calendar"
            onClicked: root.togglePopup("calendar")
        }

        Row {
            id: rightRow

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            StatusGroup {
                id: statusGroup

                anchors.verticalCenter: parent.verticalCenter
                open: root.activePopup === "system"
                onClicked: root.togglePopup("system")
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 18

                BarDivider {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    StayAwakeButton {}

                    BellButton {
                        open: root.activePopup === "notifications"
                        onClicked: root.togglePopup("notifications")
                    }

                    VolumeButton {
                        open: root.activePopup === "volume"
                        onClicked: root.togglePopup("volume")
                    }

                    BluetoothButton {
                        open: root.activePopup === "bluetooth"
                        onClicked: root.togglePopup("bluetooth")
                    }

                    NetworkButton {
                        open: root.activePopup === "network"
                        onClicked: root.togglePopup("network")
                    }

                    // Trennstrich mit 8 px Rand auf beiden Seiten.
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 17
                        height: 16

                        BarDivider {
                            anchors.centerIn: parent
                        }
                    }

                    PowerButton {
                        open: root.activePopup === "power"
                        onClicked: root.togglePopup("power")
                    }
                }
            }
        }
    }
}
