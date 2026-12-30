pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Warms the screen's colors for as long as hyprsunset is running
Singleton {
    id: root

    property alias enabled: settings.enabled
    // In kelvin. Lower is warmer, and 6500 is about normal.
    readonly property int temperature: 4000

    function toggle() {
        enabled = !enabled;
    }

    Process {
        running: root.enabled && !retry.running
        command: ["hyprsunset", "--temperature", root.temperature]
        onExited: if (root.enabled) retry.start()
    }

    // Starts it again if it stops by itself
    Timer {
        id: retry
        interval: 5000
    }

    // Remembered, so that it stays on when Quickshell restarts
    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/blasphemy/night-light.json"
        // Doesn't exist until it's first switched on
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings

            property bool enabled: false
        }
    }
}
