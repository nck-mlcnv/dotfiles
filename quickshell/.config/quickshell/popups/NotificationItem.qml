import QtQuick
import QtQuick.Layouts
import qs.common
import qs.services

Rectangle {
    id: root

    required property var modelData

    readonly property var entry: modelData
    readonly property var notification: entry.notification
    readonly property bool hovered: mouse.containsMouse || close.hovered

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + 20
    radius: 6
    color: hovered ? Theme.raised : "transparent"

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.entry.defaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.entry.activate()
    }

    RowLayout {
        id: content

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 10
        }
        spacing: 12

        NotificationIcon {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 28
            implicitHeight: 28
            radius: 6
            iconSize: 14
            entry: root.entry
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ThemedText {
                    Layout.fillWidth: true
                    text: {
                        const parts = [root.notification?.appName || "Meldung", Qt.formatTime(root.entry.time, "HH:mm")];
                        if (root.entry.critical)
                            parts.push("dringend");
                        return parts.join(" · ");
                    }
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    color: Theme.muted
                }

                NotificationCloseButton {
                    id: close

                    Layout.topMargin: -4
                    Layout.rightMargin: -4
                    onClicked: root.notification.dismiss()
                }
            }

            ThemedText {
                Layout.fillWidth: true
                text: root.notification?.summary ?? ""
                textFormat: Text.PlainText
                font.pixelSize: 12
                font.weight: Font.Bold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            ThemedText {
                Layout.fillWidth: true
                text: (root.notification?.body ?? "").replace(/\s*\n\s*/g, " ")
                textFormat: Text.PlainText
                font.pixelSize: 12
                elide: Text.ElideRight
                color: Theme.subtle
                visible: text !== ""
            }
        }
    }
}
