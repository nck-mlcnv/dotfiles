import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Eine empfangene Meldung: merkt sich die Eingangszeit und steuert ihren Toast.
Scope {
    id: root

    required property Notification notification

    readonly property var time: new Date()
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

    // Über die "default"-Aktion öffnet die App beim Klick auf die Meldung, sie ist kein Button.
    readonly property var actions: Array.from(notification?.actions ?? [])
    readonly property var defaultAction: actions.find(action => action.identifier === "default") ?? null
    readonly property var buttons: actions.filter(action => action.identifier !== "default")

    property bool read: false
    property bool toastVisible: false
    property bool hovered: false
    property real progress: 1

    function showToast() {
        if (NotificationService.doNotDisturb && !critical) {
            finishToast();
            return;
        }

        toastVisible = true;
        progress = 1;
        if (!critical)
            countdown.restart();
    }

    function finishToast() {
        countdown.stop();
        toastVisible = false;
        if (notification?.transient)
            notification.expire();
    }

    function activate() {
        defaultAction?.invoke();
    }

    NumberAnimation {
        id: countdown

        target: root
        property: "progress"
        from: 1
        to: 0
        duration: 5000
        paused: root.hovered
        onFinished: root.finishToast()
    }

    Connections {
        target: root.notification

        function onClosed() {
            NotificationService.remove(root);
        }

        // Eine App kann ihre Meldung ersetzen, dann erscheint der Toast erneut.
        function onSummaryChanged() {
            root.showToast();
        }

        function onBodyChanged() {
            root.showToast();
        }
    }
}
