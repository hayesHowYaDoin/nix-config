import Quickshell.Services.UPower
import QtQuick

Text {
    readonly property var battery: UPower.displayDevice
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool low: !pluggedIn && battery.percentage <= 0.15

    visible: battery.ready && battery.isLaptopBattery
    text: (pluggedIn ? "\u{f0084}" : "\u{f0079}") + " " + Math.round(battery.percentage * 100) + "%"
    color: low ? Theme.urgent : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    verticalAlignment: Text.AlignVCenter
    rightPadding: 10
}
