pragma Singleton

import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    id: root

    readonly property var players: Mpris.players.values.filter(p => !isProxy(p) && p.trackTitle !== "")
    // The last one to start playing, or to be picked in the player view
    property var preferred: null
    readonly property var current: players.includes(preferred) ? preferred : players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool playing: players.some(p => p.isPlaying)

    // True for a moment after a new track starts
    readonly property bool announcing: justStarted && current !== null
    property bool justStarted: false

    readonly property string track: current ? current.trackTitle + "\n" + current.trackArtist : ""
    property string announcedTrack: ""

    // playerctld repeats whatever another player reports
    function isProxy(player): bool {
        return player.dbusName.endsWith(".playerctld");
    }

    function announce() {
        if (!current?.isPlaying || track === announcedTrack) return;
        announcedTrack = track;
        if (settling.running) return;
        justStarted = true;
        announceTimer.restart();
    }

    onTrackChanged: announce()

    Connections {
        target: root.current
        function onIsPlayingChanged() { root.announce() }
    }

    Instantiator {
        model: Mpris.players

        Connections {
            required property var modelData

            function prefer() {
                if (modelData.isPlaying && !root.isProxy(modelData)) root.preferred = modelData;
            }

            target: modelData
            function onIsPlayingChanged() { prefer() }
            Component.onCompleted: prefer()
        }
    }

    // Whatever is already playing at startup isn't news
    Timer {
        id: settling
        interval: 1000
        running: true
    }

    Timer {
        id: announceTimer
        interval: 3000
        onTriggered: root.justStarted = false
    }
}
