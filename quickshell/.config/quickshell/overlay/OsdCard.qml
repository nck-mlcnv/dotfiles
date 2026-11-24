import QtQuick
import QtQuick.Layouts
import qs.common

Rectangle {
    id: root

    required property var notice

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 26
    radius: 10
    color: Qt.alpha(Theme.bar, 0.96)
    border.width: 1
    border.color: Theme.border

    ColumnLayout {
        id: column

        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: 17
            rightMargin: 17
        }
        spacing: 8

        ThemedText {
            Layout.fillWidth: true
            text: root.notice.label ?? ""
            font.pixelSize: 11
            elide: Text.ElideRight
            color: Theme.muted
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Icon {
                name: root.notice.icon
                size: 18
                color: root.notice.muted ? Theme.muted : Theme.text
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: Theme.active

                Rectangle {
                    width: parent.width * Math.min(root.notice.fraction ?? 0, 1)
                    height: parent.height
                    radius: 2
                    color: root.notice.muted ? Theme.inactive : Theme.accent
                }
            }

            ThemedText {
                Layout.preferredWidth: 48
                horizontalAlignment: Text.AlignRight
                text: root.notice.value ?? ""
                font.pixelSize: 12
                font.weight: Font.Bold
            }
        }
    }
}
