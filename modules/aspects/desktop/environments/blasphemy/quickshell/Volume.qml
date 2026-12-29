import Quickshell.Services.Pipewire
import QtQuick

// Click to mute, scroll to change the volume
BarButton {
    QtObject {
        id: icons

        readonly property string muted: "\u{f0581}"
        readonly property string normal: "\u{f057e}"
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    readonly property bool muted: audio?.muted ?? false
    readonly property string icon: muted ? icons.muted : icons.normal

    visible: sink?.ready ?? false
    text: icon + " " + Math.round((audio?.volume ?? 0) * 100) + "%"
    textColor: muted ? Theme.muted : Theme.text

    onClicked: audio.muted = !audio.muted
    onWheel: wheel => {
        // One notch of a mouse wheel is 120, and changes the volume by 5%
        const change = wheel.angleDelta.y / 120 * 0.05;
        audio.volume = Math.max(0, Math.min(1, audio.volume + change));
    }

    // PipeWire only reports volume for objects that are tracked
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }
}
