pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property string brief: Qt.formatDateTime(clock.date, "h:mm AP")
    readonly property string full: Qt.formatDateTime(clock.date, "dddd, MMMM d")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
