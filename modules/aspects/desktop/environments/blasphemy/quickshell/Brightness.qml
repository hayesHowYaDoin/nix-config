pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    readonly property real level: Number(current.text()) / Number(max.text())
    readonly property bool ready: device !== "" && isFinite(level)

    property string device: ""

    // The device name depends on the graphics hardware
    Process {
        running: true
        command: ["sh", "-c", "ls -d /sys/class/backlight/* 2>/dev/null | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: device = text.trim()
        }
    }

    FileView {
        id: max
        path: device && device + "/max_brightness"
    }

    FileView {
        id: current
        path: device && device + "/brightness"
        watchChanges: true
        onFileChanged: reload()
    }
}
