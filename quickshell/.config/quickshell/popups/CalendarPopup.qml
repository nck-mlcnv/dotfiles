import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common

BarPopup {
    id: root

    readonly property var weekdays: ["Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"]
    readonly property var months: ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]

    // Angezeigter Monat relativ zum aktuellen.
    property int monthOffset: 0

    readonly property int todayYear: clock.date.getFullYear()
    readonly property int todayMonth: clock.date.getMonth()
    readonly property int todayDay: clock.date.getDate()

    readonly property var shownFirst: new Date(todayYear, todayMonth + monthOffset, 1)
    readonly property int shownYear: shownFirst.getFullYear()
    readonly property int shownMonth: shownFirst.getMonth()

    readonly property int weekColumnWidth: 28

    // Je Woche acht Zellen: Kalenderwoche, dann Montag bis Sonntag. day ist 0 außerhalb des Monats.
    readonly property var cells: {
        const year = shownYear;
        const month = shownMonth;
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        const leadingDays = (new Date(year, month, 1).getDay() + 6) % 7;
        const rows = Math.ceil((leadingDays + daysInMonth) / 7);
        const result = [];
        for (let row = 0; row < rows; row++) {
            result.push({
                label: String(isoWeek(new Date(year, month, 1 - leadingDays + row * 7))),
                day: 0
            });
            for (let weekday = 0; weekday < 7; weekday++) {
                const day = row * 7 + weekday - leadingDays + 1;
                const inMonth = day >= 1 && day <= daysInMonth;
                result.push({
                    label: inMonth ? String(day) : "",
                    day: inMonth ? day : 0
                });
            }
        }
        return result;
    }

    function isoWeek(date: var): int {
        const d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
        const weekday = d.getUTCDay() || 7;
        d.setUTCDate(d.getUTCDate() + 4 - weekday);
        const firstOfYear = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
        return Math.ceil(((d - firstOfYear) / 86400000 + 1) / 7);
    }

    // Ganzzahlige Spaltengrenzen, damit Kreis und Zahl auf denselben Pixeln liegen.
    function columnX(column: int): int {
        if (column === 0)
            return 0;
        const dayWidth = (cardWidth - 22 - weekColumnWidth) / 7;
        return weekColumnWidth + Math.round((column - 1) * dayWidth);
    }

    cardWidth: 300
    spacing: 12

    SystemClock {
        id: clock

        precision: SystemClock.Hours
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
        Layout.topMargin: 4
        spacing: 4

        ThemedText {
            text: root.weekdays[clock.date.getDay()]
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.letterSpacing: 1.2
            font.capitalization: Font.AllUppercase
            color: Theme.muted
        }

        ThemedText {
            text: `${root.todayDay}. ${root.months[root.todayMonth]} ${root.todayYear}`
            font.pixelSize: 18
            font.weight: Font.Bold
        }
    }

    PopupDivider {}

    PopupHeader {
        title: `${root.months[root.shownMonth]} ${root.shownYear}`
        controlsMargin: 0

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            PopupIconButton {
                icon: "chevron-left"
                iconColor: Theme.text
                onClicked: root.monthOffset--
            }

            PopupIconButton {
                icon: "chevron-right"
                iconColor: Theme.text
                onClicked: root.monthOffset++
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Item {
            Layout.fillWidth: true
            implicitHeight: 24

            Repeater {
                model: ["KW", "Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]

                ThemedText {
                    required property int index
                    required property string modelData

                    x: root.columnX(index)
                    width: root.columnX(index + 1) - x
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: modelData
                    font.pixelSize: 11
                    color: Theme.muted
                }
            }
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: root.cells.length / 8 * 32

            Repeater {
                model: root.cells

                Item {
                    id: cell

                    required property int index
                    required property var modelData

                    readonly property int column: index % 8
                    readonly property bool isToday: root.monthOffset === 0 && modelData.day === root.todayDay

                    x: root.columnX(column)
                    y: Math.floor(index / 8) * 32
                    width: root.columnX(column + 1) - x
                    height: 32

                    Rectangle {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        radius: 13
                        color: Theme.accent
                        visible: cell.isToday
                    }

                    ThemedText {
                        anchors.centerIn: parent
                        text: cell.modelData.label
                        font.pixelSize: cell.column === 0 ? 11 : 12
                        font.weight: cell.isToday ? Font.Bold : Font.Normal
                        color: {
                            if (cell.column === 0)
                                return Theme.muted;
                            return cell.isToday ? Theme.onAccent : Theme.text;
                        }
                    }
                }
            }
        }
    }

    PopupDivider {}

    PopupFooter {
        icon: "calendar"
        label: "Heute"
        showChevron: false
        trailingText: `KW ${root.isoWeek(new Date(root.todayYear, root.todayMonth, root.todayDay))}`
        onClicked: root.monthOffset = 0
    }
}
