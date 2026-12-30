pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Colors and font both come from Stylix
Singleton {
    readonly property var palette: JSON.parse(file.text())

    readonly property color background: "#" + palette.base00
    readonly property color surface: "#" + palette.base01
    readonly property color text: "#" + palette.base05
    readonly property color muted: "#" + palette.base04
    readonly property color accent: "#" + palette.base0D
    readonly property color urgent: "#" + palette.base08

    readonly property string fontFamily: "monospace"
    readonly property int fontSize: 13
    // Enlarges the whole island. Sizes everywhere else are before this.
    readonly property real scale: 1.1

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/stylix/palette.json"
        blockLoading: true
    }
}
