pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Einzige Farbquelle ist ~/.config/theme/palette.json. Änderungen greifen live.
Singleton {
    readonly property color bg: palette.bg
    readonly property color base: palette.base
    readonly property color bar: palette.bar
    readonly property color raised: palette.raised
    readonly property color surface: palette.surface
    readonly property color border: palette.border
    readonly property color active: palette.active
    readonly property color inactive: palette.inactive
    readonly property color muted: palette.muted
    readonly property color subtle: palette.subtle
    readonly property color text: palette.text
    readonly property color accent: palette.accent
    readonly property color onAccent: palette.onAccent

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int barHeight: 34

    FileView {
        path: Quickshell.env("HOME") + "/.config/theme/palette.json"
        // Beim Start blockierend lesen, sonst blitzt die Leiste einmal farblos auf.
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: palette

            property string bg
            property string base
            property string bar
            property string raised
            property string surface
            property string border
            property string active
            property string inactive
            property string muted
            property string subtle
            property string text
            property string accent
            property string onAccent
        }
    }
}
