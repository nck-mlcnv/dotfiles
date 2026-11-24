pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    // Das tatsächlich aktive Gerät, nicht das konfigurierte (§5.1).
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    // Nur echte Geräte: blendet EasyEffects und andere virtuelle Knoten aus.
    readonly property var outputs: Pipewire.nodes.values.filter(node => isHardware(node) && node.isSink)
    readonly property var inputs: Pipewire.nodes.values.filter(node => isHardware(node) && !node.isSink)

    function isHardware(node: PwNode): bool {
        return node.audio !== null && !node.isStream && /^(alsa|bluez)_(output|input)\./.test(node.name);
    }

    function volume(node: PwNode): real {
        return node?.audio?.volume ?? 0;
    }

    function isMuted(node: PwNode): bool {
        return node?.audio?.muted ?? false;
    }

    function setVolume(node: PwNode, value: real) {
        if (!node?.audio)
            return;

        node.audio.muted = false;
        node.audio.volume = value;
    }

    function toggleMute(node: PwNode) {
        if (node?.audio)
            node.audio.muted = !node.audio.muted;
    }

    function setDefault(node: PwNode) {
        if (node.isSink)
            Pipewire.preferredDefaultAudioSink = node;
        else
            Pipewire.preferredDefaultAudioSource = node;
    }

    function label(node: PwNode): string {
        if (!node?.audio)
            return "n/a";
        return isMuted(node) ? "stumm" : `${Math.round(volume(node) * 100)}%`;
    }

    function displayName(node: PwNode): string {
        return node.description || node.nickname || node.name;
    }

    function deviceIcon(node: PwNode): string {
        if (/hdmi|displayport/i.test(node.name))
            return "monitor";
        return /^bluez_|usb-/.test(node.name) ? "headphones" : "speaker";
    }

    // Lautstärke und Stumm-Zustand sind nur für gebundene Knoten gültig.
    PwObjectTracker {
        objects: [root.sink, root.source].filter(node => node !== null)
    }
}
