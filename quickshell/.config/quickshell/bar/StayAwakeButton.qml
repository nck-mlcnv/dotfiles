import QtQuick
import qs.common
import qs.services

// Nur zu sehen, solange der automatische Ruhezustand aus ist. Ein Klick schaltet ihn wieder ein.
BarButton {
    visible: StayAwake.active
    onClicked: StayAwake.toggle()

    Icon {
        anchors.centerIn: parent
        name: "coffee"
    }
}
