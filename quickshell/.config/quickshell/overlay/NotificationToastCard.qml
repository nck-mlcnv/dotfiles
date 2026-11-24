import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.common
import qs.popups
import qs.services

Rectangle {
    id: root

    required property var modelData

    readonly property var entry: modelData
    readonly property var notification: entry.notification

    // Solange der Zeiger darauf liegt, läuft die Zeit nicht ab.
    property int hoveredButtons: 0
    readonly property bool hovered: mouse.containsMouse || close.hovered || hoveredButtons > 0

    onHoveredChanged: entry.hovered = hovered

    width: 360
    implicitHeight: content.implicitHeight + 26
    radius: 8
    color: Qt.alpha(Theme.bar, 0.97)
    border.width: 1
    border.color: entry.critical ? Theme.accent : Theme.border

    RectangularShadow {
        z: -1
        anchors.fill: parent
        offset.y: 12
        blur: 32
        radius: 8
        color: Qt.rgba(0, 0, 0, 0.5)
    }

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
            margins: 13
        }
        spacing: 12

        NotificationIcon {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 32
            implicitHeight: 32
            radius: 8
            entry: root.entry
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ThemedText {
                    Layout.fillWidth: true
                    text: {
                        const parts = [root.notification?.appName || "Meldung", NotificationService.age(root.entry.time)];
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
                maximumLineCount: 3
                elide: Text.ElideRight
            }

            ThemedText {
                Layout.fillWidth: true
                text: root.notification?.body ?? ""
                textFormat: Text.PlainText
                font.pixelSize: 12
                lineHeight: 1.5
                wrapMode: Text.Wrap
                maximumLineCount: 5
                elide: Text.ElideRight
                color: Theme.subtle
                visible: text !== ""
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 6
                visible: root.entry.buttons.length > 0

                Repeater {
                    model: root.entry.buttons

                    PopupSmallButton {
                        required property var modelData

                        label: modelData.text
                        onHoveredChanged: root.hoveredButtons += hovered ? 1 : -1
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            bottom: parent.bottom
            leftMargin: 6
            bottomMargin: 1
        }
        width: (parent.width - 12) * root.entry.progress
        height: 2
        radius: 1
        color: Theme.inactive
        visible: !root.entry.critical
    }
}
