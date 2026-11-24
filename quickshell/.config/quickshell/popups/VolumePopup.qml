import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

BarPopup {
    id: root

    cardWidth: 320

    PopupHeader {
        title: "Lautstärke"
    }

    VolumeControl {
        node: Audio.sink
        icon: "volume-2"
        mutedIcon: "volume-x"
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        PopupSectionTitle {
            Layout.bottomMargin: 4
            text: "Ausgabe"
        }

        AudioDeviceList {
            devices: Audio.outputs
            current: Audio.sink
        }
    }

    PopupDivider {}

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 10

        PopupSectionTitle {
            text: "Eingabe"
        }

        VolumeControl {
            node: Audio.source
            icon: "mic"
            mutedIcon: "mic-off"
        }

        // Die Geräteliste lohnt sich erst ab zwei Mikrofonen.
        AudioDeviceList {
            visible: Audio.inputs.length > 1
            devices: Audio.inputs
            current: Audio.source
        }
    }

    PopupDivider {}

    PopupFooter {
        icon: "sliders-horizontal"
        label: "Mixer öffnen"
        onClicked: {
            Quickshell.execDetached(["pavucontrol"]);
            root.closeRequested();
        }
    }
}
