import QtQuick
import QtQuick.Effects
import Quickshell
import qs.common

// Die SVGs in icons/ sind weiß und werden hier auf die Theme-Farbe getönt.
Image {
    id: root

    required property string name
    property color color: Theme.text
    property int size: 15

    width: size
    height: size
    source: Quickshell.shellPath(`icons/${name}.svg`)
    sourceSize: Qt.size(size, size)

    layer.enabled: true
    layer.effect: MultiEffect {
        colorization: 1
        colorizationColor: root.color
    }
}
