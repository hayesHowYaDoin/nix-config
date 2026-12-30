pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// How far Hyprland keeps windows from the top edge (gaps_out)
Singleton {
    id: root

    property int top: 0

    Process {
        id: query

        running: true
        command: ["hyprctl", "-j", "getoption", "general:gaps_out"]
        stdout: StdioCollector {
            // Four numbers, starting with the top
            onStreamFinished: root.top = parseInt(JSON.parse(text).css) || 0
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") query.running = true;
        }
    }
}
