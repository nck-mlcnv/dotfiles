pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool doNotDisturb: false
    property bool centerOpen: false

    // Das Neueste zuerst.
    property var entries: []

    readonly property var history: entries.filter(entry => !entry.notification?.transient)
    readonly property bool hasUnread: history.some(entry => !entry.read)
    readonly property var toasts: entries.filter(entry => entry.toastVisible).slice(0, 5)

    readonly property var now: clock.date

    onCenterOpenChanged: {
        if (centerOpen)
            history.forEach(entry => entry.read = true);
    }

    function add(notification: var) {
        notification.tracked = true;

        // Nach einem Neuladen der Shell kommen die alten Meldungen noch einmal an.
        const carriedOver = notification.lastGeneration;
        const entry = entryComponent.createObject(root, {
            notification: notification,
            read: centerOpen || carriedOver
        });
        entries = [entry].concat(entries);

        if (history.length > 100)
            history[history.length - 1].notification.dismiss();
        if (!carriedOver)
            entry.showToast();
    }

    function remove(entry: var) {
        entries = entries.filter(other => other !== entry);
        entry.destroy();
    }

    function clearAll() {
        history.forEach(entry => entry.notification.dismiss());
    }

    function closeToasts() {
        toasts.forEach(entry => entry.finishToast());
    }

    function age(time: var): string {
        const minutes = Math.floor((now - time) / 60000);
        if (minutes < 1)
            return "jetzt";
        return minutes < 60 ? `vor ${minutes} min` : `vor ${Math.floor(minutes / 60)} h`;
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Component {
        id: entryComponent

        NotificationEntry {}
    }

    NotificationServer {
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notification => root.add(notification)
    }

    IpcHandler {
        target: "notifications"

        function toggleDnd(): void {
            root.doNotDisturb = !root.doNotDisturb;
        }

        function closeToasts(): void {
            root.closeToasts();
        }
    }
}
