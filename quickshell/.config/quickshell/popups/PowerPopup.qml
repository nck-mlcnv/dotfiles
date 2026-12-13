import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.services

BarPopup {
    id: root

    // "", "reboot" oder "poweroff". Solange gesetzt, ersetzt die Bestätigung das Menü.
    property string pendingCommand: ""
    property real progress: 1

    readonly property int secondsLeft: Math.ceil(progress * 10)

    cardWidth: 240
    spacing: 10

    function uptimeLabel(seconds: var): string {
        if (seconds === null)
            return "";

        const minutes = Math.floor(seconds / 60);
        const days = Math.floor(minutes / 1440);
        const hours = Math.floor(minutes / 60) % 24;
        if (days > 0)
            return `Laufzeit ${days} d ${hours} h`;
        return hours > 0 ? `Laufzeit ${hours} h ${minutes % 60} min` : `Laufzeit ${minutes} min`;
    }

    function run(command: var) {
        Quickshell.execDetached(command);
        closeRequested();
    }

    function logOut() {
        Hyprland.dispatch("hl.dsp.exit()");
        closeRequested();
    }

    function ask(command: string) {
        pendingCommand = command;
        countdown.restart();
    }

    function cancel() {
        countdown.stop();
        pendingCommand = "";
        progress = 1;
    }

    function confirm() {
        const command = pendingCommand;
        countdown.stop();
        pendingCommand = "";
        run(["systemctl", command]);
    }

    // Schließt sich das Popup vorher, wird die Animation mit zerstört und nichts passiert.
    NumberAnimation {
        id: countdown

        target: root
        property: "progress"
        from: 1
        to: 0
        duration: 10000
        onFinished: root.confirm()
    }

    PopupHeader {
        title: "Energie"
        controlsMargin: 10
        visible: root.pendingCommand === ""

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.uptimeLabel(SystemStats.uptime)
            font.pixelSize: 11
            color: Theme.muted
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        visible: root.pendingCommand === ""

        PopupRow {
            implicitHeight: 34
            icon: "lock"
            label: "Sperren"
            onClicked: root.run(["loginctl", "lock-session"])
        }

        PopupRow {
            implicitHeight: 34
            icon: "log-out"
            label: "Abmelden"
            onClicked: root.logOut()
        }
    }

    PopupDivider {
        visible: root.pendingCommand === ""
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 4
        Layout.preferredHeight: 34
        spacing: 10
        visible: root.pendingCommand === ""

        Icon {
            name: "coffee"
            color: StayAwake.active ? Theme.text : Theme.muted
        }

        ThemedText {
            Layout.fillWidth: true
            text: "Wach bleiben"
            font.pixelSize: 12
        }

        PopupSwitch {
            checked: StayAwake.active
            onToggled: StayAwake.toggle()
        }
    }

    PopupDivider {
        visible: root.pendingCommand === ""
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        visible: root.pendingCommand === ""

        PopupRow {
            implicitHeight: 34
            icon: "moon"
            label: "Ruhezustand"
            onClicked: root.run(["systemctl", "suspend"])
        }

        PopupRow {
            implicitHeight: 34
            icon: "rotate-ccw"
            label: "Neustart"
            onClicked: root.ask("reboot")
        }

        PopupRow {
            implicitHeight: 34
            icon: "power"
            label: "Herunterfahren"
            onClicked: root.ask("poweroff")
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
        Layout.topMargin: 6
        Layout.bottomMargin: 4
        spacing: 12
        visible: root.pendingCommand !== ""

        ThemedText {
            text: root.pendingCommand === "reboot" ? "Neu starten?" : "Herunterfahren?"
            font.pixelSize: 13
            font.weight: Font.Bold
        }

        ThemedText {
            Layout.fillWidth: true
            text: root.pendingCommand === "reboot" ? `Das System startet in ${root.secondsLeft} s neu.` : `Das System fährt in ${root.secondsLeft} s herunter.`
            font.pixelSize: 12
            lineHeight: 1.5
            wrapMode: Text.Wrap
            color: Theme.muted
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Theme.active

            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 2
                color: Theme.accent
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 8

            PopupSmallButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 100
                implicitHeight: 30
                fontSize: 12
                label: "Abbrechen"
                onClicked: root.cancel()
            }

            PopupSmallButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 100
                implicitHeight: 30
                fontSize: 12
                primary: true
                label: "Jetzt"
                onClicked: root.confirm()
            }
        }
    }
}
