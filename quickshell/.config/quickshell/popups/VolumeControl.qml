import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.common
import qs.services

RowLayout {
    id: root

    required property PwNode node
    required property string icon
    required property string mutedIcon

    readonly property bool muted: Audio.isMuted(node)

    Layout.fillWidth: true
    Layout.leftMargin: 10
    Layout.rightMargin: 10
    spacing: 12

    // Nimmt im Layout nur die Icon-Breite ein, die Klickfläche ragt darüber hinaus.
    Item {
        implicitWidth: 15
        implicitHeight: 15

        PopupIconButton {
            anchors.centerIn: parent
            icon: root.muted ? root.mutedIcon : root.icon
            iconColor: Theme.text
            checked: root.muted
            onClicked: Audio.toggleMute(root.node)
        }
    }

    PopupSlider {
        value: Audio.volume(root.node)
        dimmed: root.muted
        onMoved: value => Audio.setVolume(root.node, value)
    }

    ThemedText {
        Layout.preferredWidth: 44
        horizontalAlignment: Text.AlignRight
        text: Audio.label(root.node)
        font.pixelSize: 12
        font.weight: Font.Bold
    }
}
