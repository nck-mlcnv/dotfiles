import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common
import qs.services

ColumnLayout {
    id: root

    required property var row

    spacing: 8

    ThemedText {
        Layout.fillWidth: true
        Layout.leftMargin: 2
        Layout.rightMargin: 2
        text: `${NetworkService.securityLabel(root.row.modelData)}. Einrichtung über Netzwerkeinstellungen.`
        font.pixelSize: 11
        lineHeight: 1.5
        wrapMode: Text.Wrap
        color: Theme.subtle
    }

    Row {
        Layout.alignment: Qt.AlignRight
        spacing: 8

        PopupSmallButton {
            label: "Abbrechen"
            onClicked: root.row.cancel()
        }

        PopupSmallButton {
            label: "Einstellungen öffnen"
            trailingIcon: "chevron-right"
            onClicked: {
                Quickshell.execDetached(["nm-connection-editor"]);
                root.row.popup.closeRequested();
            }
        }
    }
}
