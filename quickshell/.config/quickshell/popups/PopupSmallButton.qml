import QtQuick
import qs.common

Rectangle {
    id: root

    required property string label
    property bool primary: false
    property bool busy: false
    property string trailingIcon: ""
    property int fontSize: 11
    readonly property alias hovered: mouse.containsMouse

    signal clicked

    implicitWidth: content.implicitWidth + 20 + (trailingIcon === "" ? 0 : -2)
    implicitHeight: 26
    radius: 6
    color: {
        if (primary)
            return enabled || busy ? Theme.accent : Theme.active;
        return enabled && mouse.containsMouse ? Theme.surface : "transparent";
    }
    border.width: primary ? 0 : 1
    border.color: Theme.border

    Row {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Spinner {
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.onAccent
            visible: root.busy
        }

        ThemedText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.pixelSize: root.fontSize
            font.weight: root.primary ? Font.Bold : Font.Normal
            color: {
                if (root.primary)
                    return root.enabled || root.busy ? Theme.onAccent : Theme.subtle;
                return root.enabled ? Theme.text : Theme.muted;
            }
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.trailingIcon === "" ? "chevron-right" : root.trailingIcon
            size: 12
            color: Theme.muted
            visible: root.trailingIcon !== ""
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
