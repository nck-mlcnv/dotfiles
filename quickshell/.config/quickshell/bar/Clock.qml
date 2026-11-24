import QtQuick
import Quickshell
import qs.common

BarButton {
    id: root

    // Eigene Kurzformen: Qts de_DE-Locale liefert "So." und "Okt." mit Punkt.
    readonly property var weekdays: ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]
    readonly property var months: ["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"]

    implicitWidth: time.implicitWidth + 10 + date.implicitWidth + 20

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ThemedText {
        id: time

        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        text: Qt.formatTime(clock.date, "HH:mm")
        font.pixelSize: 14
        font.weight: Font.Bold
    }

    ThemedText {
        id: date

        anchors {
            left: time.right
            leftMargin: 10
            baseline: time.baseline
        }
        text: {
            const d = clock.date;
            return `${root.weekdays[d.getDay()]}, ${d.getDate()}. ${root.months[d.getMonth()]} ${d.getFullYear()}`;
        }
        font.pixelSize: 13
        color: root.open ? Theme.subtle : Theme.muted
    }
}
