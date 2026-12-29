import Quickshell.Services.Pipewire
import QtQuick

// Click to mute, scroll to change the volume
MouseArea {
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null

    visible: sink?.ready ?? false
    implicitWidth: label.implicitWidth + 20
    cursorShape: Qt.PointingHandCursor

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

    Text {
        id: label

        readonly property bool muted: parent.audio?.muted ?? false
        readonly property string icon: muted ? "\u{f0581}" : "\u{f057e}"

        anchors.centerIn: parent
        text: icon + " " + Math.round((parent.audio?.volume ?? 0) * 100) + "%"
        color: muted ? Theme.muted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
