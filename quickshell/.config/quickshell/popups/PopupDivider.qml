import QtQuick
import QtQuick.Layouts
import qs.common

// Volle Popup-Breite, also auch über das Padding hinweg.
Rectangle {
    Layout.fillWidth: true
    Layout.leftMargin: -10
    Layout.rightMargin: -10
    implicitHeight: 1
    color: Theme.border
}
