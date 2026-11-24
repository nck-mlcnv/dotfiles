import QtQuick
import QtQuick.Layouts
import qs.common
import qs.services

BarPopup {
    id: root

    // Nach Tagen gruppiert, das Neueste zuerst.
    readonly property var groups: {
        const now = NotificationService.now;
        const today = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
        const result = [];
        for (const entry of NotificationService.history) {
            const day = new Date(entry.time.getFullYear(), entry.time.getMonth(), entry.time.getDate()).getTime();
            const daysAgo = Math.round((today - day) / 86400000);
            const label = daysAgo === 0 ? "Heute" : daysAgo === 1 ? "Gestern" : Qt.formatDate(entry.time, "dd.MM.yyyy");
            const last = result[result.length - 1];
            if (last?.label === label)
                last.entries.push(entry);
            else
                result.push({ label: label, entries: [entry] });
        }
        return result;
    }

    readonly property bool isEmpty: NotificationService.history.length === 0

    cardWidth: 380
    spacing: 10

    Component.onCompleted: NotificationService.centerOpen = true
    Component.onDestruction: NotificationService.centerOpen = false

    Item {
        Layout.fillWidth: true
        implicitHeight: 28

        Row {
            anchors {
                left: parent.left
                leftMargin: 10
                verticalCenter: parent.verticalCenter
            }
            spacing: 8

            ThemedText {
                anchors.verticalCenter: parent.verticalCenter
                text: "Benachrichtigungen"
                font.pixelSize: 13
                font.weight: Font.Bold
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(18, count.implicitWidth + 12)
                height: 18
                radius: 9
                color: Theme.surface
                visible: !root.isEmpty

                ThemedText {
                    id: count

                    anchors.centerIn: parent
                    text: NotificationService.history.length
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            width: clearLabel.implicitWidth + 20
            height: 28
            radius: 6
            color: clearMouse.containsMouse ? Theme.surface : "transparent"
            visible: !root.isEmpty

            ThemedText {
                id: clearLabel

                anchors.centerIn: parent
                text: "Alle löschen"
                font.pixelSize: 11
                color: Theme.subtle
            }

            MouseArea {
                id: clearMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: NotificationService.clearAll()
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 36
        radius: 6
        color: Theme.raised

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 10
                rightMargin: 4
            }
            spacing: 10

            Icon {
                name: "bell-off"
                color: NotificationService.doNotDisturb ? Theme.text : Theme.muted
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                ThemedText {
                    Layout.fillWidth: true
                    text: "Nicht stören"
                    font.pixelSize: 12
                }

                ThemedText {
                    Layout.fillWidth: true
                    text: "Nur dringende werden angezeigt"
                    font.pixelSize: 11
                    color: Theme.muted
                    visible: NotificationService.doNotDisturb
                }
            }

            PopupSwitch {
                checked: NotificationService.doNotDisturb
                onToggled: NotificationService.doNotDisturb = !NotificationService.doNotDisturb
            }
        }
    }

    PopupDivider {}

    Item {
        Layout.fillWidth: true
        implicitHeight: emptyState.implicitHeight + 80
        visible: root.isEmpty

        Column {
            id: emptyState

            anchors.centerIn: parent
            spacing: 10

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "bell"
                size: 24
                color: Theme.inactive
            }

            ThemedText {
                text: "Keine Benachrichtigungen"
                font.pixelSize: 12
                color: Theme.muted
            }
        }
    }

    Flickable {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 470)
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        visible: !root.isEmpty

        ColumnLayout {
            id: list

            width: parent.width
            spacing: 10

            Repeater {
                model: root.groups

                ColumnLayout {
                    id: group

                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 2

                    ThemedText {
                        Layout.leftMargin: 10
                        Layout.bottomMargin: 4
                        text: group.modelData.label
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.2
                        font.capitalization: Font.AllUppercase
                        color: Theme.muted
                    }

                    Repeater {
                        model: group.modelData.entries

                        NotificationItem {}
                    }
                }
            }
        }
    }
}
