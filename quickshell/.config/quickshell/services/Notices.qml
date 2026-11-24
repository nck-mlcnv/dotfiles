pragma Singleton

import QtQuick
import Quickshell

// Der eine Platz unten mittig: OSD und Geräte-Toasts teilen ihn sich, das Neueste gewinnt.
Singleton {
    id: root

    // Bleibt nach dem Ausblenden gesetzt, damit die Anzeige nie ohne Inhalt dasteht.
    property var current: ({
            type: "none",
            icon: "volume-2"
        })
    property bool showing: false

    function showOsd(notice: var) {
        present(notice, "osd", 1500);
    }

    function showToast(notice: var) {
        present(notice, "toast", 3000);
    }

    function present(notice: var, type: string, duration: int) {
        notice.type = type;
        current = notice;
        showing = true;
        hideTimer.interval = duration;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer

        onTriggered: root.showing = false
    }
}
