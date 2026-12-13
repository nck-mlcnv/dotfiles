pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Setzt den automatischen Ruhezustand aus. hypridle liest vor dem Einschlafen dieselbe Datei
// (hypr/.config/hypr/hypridle.conf). Bildschirm aus und Ruhezustand von Hand gehen weiterhin.
Singleton {
    id: root

    property bool active: false

    function toggle() {
        active = !active;
        stateFile.setText(active ? "on\n" : "off\n");
    }

    Component.onCompleted: active = stateFile.text().trim() === "on"

    // Im Laufzeitverzeichnis: Der Zustand übersteht ein Neuladen der Shell, aber keinen Neustart.
    FileView {
        id: stateFile

        path: Quickshell.env("XDG_RUNTIME_DIR") + "/stay-awake"
        blockLoading: true
        // Vor dem ersten Umschalten gibt es die Datei nicht.
        printErrors: false
    }

    // SUPER + I in hypr/.config/hypr/hyprland.lua
    IpcHandler {
        target: "stayawake"

        function toggle(): void {
            root.toggle();
            Notices.showToast({
                icon: root.active ? "coffee" : "moon",
                neutral: !root.active,
                title: root.active ? "PC bleibt wach" : "PC schläft wieder automatisch"
            });
        }
    }
}
