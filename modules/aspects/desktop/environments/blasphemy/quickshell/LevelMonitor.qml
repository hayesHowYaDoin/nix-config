pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Becomes active briefly whenever the volume or brightness changes
Singleton {
    id: root

    property string icon: ""
    property real level: 0
    property bool dimmed: false
    readonly property bool active: hideTimer.running

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    function show(newIcon: string, newLevel: real, newDimmed: bool) {
        if (settling.running) return;
        icon = newIcon;
        level = Math.max(0, Math.min(1, newLevel));
        dimmed = newDimmed;
        hideTimer.restart();
    }

    function showVolume() {
        if (sink?.ready) show(muted ? icons.muted : icons.volume, volume, muted);
    }

    onVolumeChanged: showVolume()
    onMutedChanged: showVolume()

    // Loading a value counts as a change, so ignore them just after startup
    // and after switching output, such as when headphones are plugged in
    onSinkChanged: settling.restart()

    QtObject {
        id: icons

        readonly property string volume: "\u{f057e}"
        readonly property string muted: "\u{f0581}"
        readonly property string brightness: "\u{f00e0}"
    }

    Timer {
        id: settling
        interval: 500
        running: true
    }

    Timer {
        id: hideTimer
        interval: 1500
    }

    Connections {
        target: Brightness
        function onLevelChanged() {
            if (Brightness.ready) root.show(icons.brightness, Brightness.level, false);
        }
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }
}
