import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.services

ColumnLayout {
    id: root

    required property var devices
    required property PwNode current

    Layout.fillWidth: true
    spacing: 2

    Repeater {
        model: ScriptModel {
            values: root.devices
        }

        delegate: PopupRow {
            required property PwNode modelData

            icon: Audio.deviceIcon(modelData)
            label: Audio.displayName(modelData)
            selected: modelData === root.current
            onClicked: Audio.setDefault(modelData)
        }
    }
}
