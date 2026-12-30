pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var network: device?.networks.values.find(n => n.connected) ?? null
    readonly property bool enabled: Networking.wifiEnabled
    readonly property string icon: enabled ? strengthIcon(network?.signalStrength ?? 1) : "\u{f05aa}"

    function toggle() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function strengthIcon(strength: real): string {
        const icons = ["\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"];
        return icons[Math.max(0, Math.min(3, Math.floor(strength * 4)))];
    }
}
