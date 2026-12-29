import Quickshell.Services.UPower
import QtQuick

BarButton {
    QtObject {
        id: colors

        readonly property color low: Theme.urgent
        readonly property color normal: Theme.text
    }

    QtObject {
        id: icons

        readonly property string charging: "\u{f0084}"
        readonly property string battery: "\u{f0079}"
    }

    readonly property var battery: UPower.displayDevice
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool low: !pluggedIn && battery.percentage <= 0.15
    readonly property string icon: pluggedIn ? icons.charging : icons.battery

    visible: battery.ready && battery.isLaptopBattery
    text: icon + " " + Math.round(battery.percentage * 100) + "%"
    textColor: low ? colors.low : colors.normal
}
