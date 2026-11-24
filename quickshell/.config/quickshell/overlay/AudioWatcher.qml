import QtQuick
import Quickshell
import qs.services

// Zeigt das OSD bei jeder Änderung von Lautstärke oder Stumm, auch durch andere Programme.
Scope {
    component NodeWatcher: Scope {
        id: watcher

        required property var node
        property bool isSink: false

        // Nach dem Start und nach einem Gerätewechsel melden Knoten ihre Werte neu.
        property bool armed: false
        property real lastVolume: -1
        property bool lastMuted: false

        function remember() {
            lastVolume = Audio.volume(node);
            lastMuted = Audio.isMuted(node);
        }

        function report() {
            const volume = Audio.volume(node);
            const muted = Audio.isMuted(node);
            const changed = Math.abs(volume - lastVolume) >= 0.005 || muted !== lastMuted;
            if (!armed || !changed)
                return;

            remember();
            Notices.showOsd({
                label: isSink ? Audio.displayName(node) : "Mikrofon",
                icon: isSink ? (muted ? "volume-x" : "volume-2") : (muted ? "mic-off" : "mic"),
                muted: muted,
                fraction: volume,
                value: muted ? "Stumm" : `${Math.round(volume * 100)}%`
            });
        }

        onNodeChanged: {
            armed = false;
            settle.restart();
        }

        Connections {
            target: watcher.node?.audio ?? null

            function onVolumesChanged() {
                watcher.report();
            }

            function onMutedChanged() {
                watcher.report();
            }
        }

        Timer {
            id: settle

            interval: 1000
            running: true
            onTriggered: {
                watcher.remember();
                watcher.armed = true;
            }
        }
    }

    NodeWatcher {
        node: Audio.sink
        isSink: true
    }

    NodeWatcher {
        node: Audio.source
    }
}
