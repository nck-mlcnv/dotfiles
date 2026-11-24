// Die Shell braucht kein Eingabe-Protokoll für IMEs. Dieses bietet nur ein Qt-Compositor an,
// Hyprland also nicht. So entfällt Qts Warnung "Trying to disable ... but 0x0 is focused".
//@ pragma Env QT_WAYLAND_TEXT_INPUT_PROTOCOL=qt_text_input_method_v1

import Quickshell
import qs.bar
import qs.overlay

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    NoticeWindow {}

    NotificationToastWindow {}

    AudioWatcher {}

    DeviceWatcher {}
}
