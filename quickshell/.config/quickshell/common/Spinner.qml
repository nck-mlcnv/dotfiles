import QtQuick

Icon {
    id: root

    name: "loader-circle"
    size: 13

    // Kein RotationAnimator: Der läuft nur im Render-Thread, und die Einfärbung per Layer bekommt davon nichts mit.
    NumberAnimation on rotation {
        from: 0
        to: 360
        duration: 900
        loops: Animation.Infinite
        running: root.visible
    }
}
