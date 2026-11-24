import QtQuick
import QtQuick.Layouts
import qs.common

ColumnLayout {
    id: root

    required property var row

    readonly property bool busy: row.phase === "connecting"
    readonly property bool failed: row.phase === "error"
    property bool revealed: false

    spacing: 8

    Connections {
        target: root.row

        function onPhaseChanged() {
            // Das Feld war während des Versuchs gesperrt und hat den Fokus verloren.
            if (root.failed) {
                input.forceActiveFocus();
                input.selectAll();
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 32
        radius: 6
        color: Theme.bar
        border.width: 1
        border.color: !root.busy && (input.activeFocus || root.failed) ? Theme.accent : Theme.border

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 10
                rightMargin: 3
            }
            spacing: 4

            TextInput {
                id: input

                Layout.fillWidth: true
                text: root.row.password
                enabled: !root.busy
                echoMode: root.revealed ? TextInput.Normal : TextInput.Password
                clip: true
                focus: true
                selectByMouse: true
                renderType: Text.NativeRendering
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: root.busy ? Theme.muted : Theme.text
                selectionColor: Theme.active
                selectedTextColor: Theme.text

                Component.onCompleted: forceActiveFocus()

                onTextEdited: root.row.editPassword(text)
                Keys.onReturnPressed: root.row.submit()
                Keys.onEnterPressed: root.row.submit()
                // Schließt nur die Eingabe, nicht das ganze Popup.
                Keys.onEscapePressed: event => {
                    root.row.cancel();
                    event.accepted = true;
                }

                ThemedText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Passwort"
                    font.pixelSize: 12
                    color: Theme.muted
                    visible: input.text === ""
                }
            }

            PopupIconButton {
                icon: root.revealed ? "eye-off" : "eye"
                iconSize: 14
                implicitWidth: 26
                implicitHeight: 26
                radius: 4
                onClicked: root.revealed = !root.revealed
            }
        }
    }

    ThemedText {
        Layout.leftMargin: 2
        Layout.topMargin: -2
        text: root.row.errorText
        font.pixelSize: 11
        color: Theme.accent
        visible: root.failed
    }

    Row {
        Layout.alignment: Qt.AlignRight
        spacing: 8

        PopupSmallButton {
            label: "Abbrechen"
            onClicked: root.row.cancel()
        }

        PopupSmallButton {
            label: root.busy ? "Verbinde …" : "Verbinden"
            primary: true
            busy: root.busy
            enabled: !root.busy && input.text !== ""
            onClicked: root.row.submit()
        }
    }
}
