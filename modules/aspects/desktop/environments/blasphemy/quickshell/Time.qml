pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property string text: Qt.formatDateTime(clock.date, "h:mm AP")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
