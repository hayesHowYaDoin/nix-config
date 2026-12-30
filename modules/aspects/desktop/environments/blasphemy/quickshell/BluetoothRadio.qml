pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var connectedDevices: adapter?.devices.values.filter(d => d.connected) ?? []
    readonly property string icon: {
        if (!enabled) return "\u{f00b2}";
        return connectedDevices.length > 0 ? "\u{f00b1}" : "\u{f00af}";
    }

    function toggle() {
        if (adapter) adapter.enabled = !adapter.enabled;
    }
}
