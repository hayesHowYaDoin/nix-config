import QtQuick

IslandView {
    id: root

    signal wifiClicked
    signal bluetoothClicked
    signal notificationsClicked
    signal systemClicked
    signal powerClicked

    implicitWidth: tiles.implicitWidth + 24
    implicitHeight: tiles.implicitHeight + 24

    Column {
        id: tiles

        anchors.centerIn: parent
        spacing: 8

        Row {
            spacing: 8

            ControlTile {
                icon: Wifi.icon
                title: "Wi-Fi"
                active: Wifi.enabled
                status: {
                    if (!Wifi.device) return "No adapter";
                    if (!Wifi.enabled) return "Off";
                    return Wifi.network?.name ?? "Not connected";
                }
                onToggled: Wifi.toggle()
                onClicked: root.wifiClicked()
            }

            ControlTile {
                icon: BluetoothRadio.icon
                title: "Bluetooth"
                active: BluetoothRadio.enabled
                status: {
                    const devices = BluetoothRadio.connectedDevices;
                    if (!BluetoothRadio.adapter) return "No adapter";
                    if (!BluetoothRadio.enabled) return "Off";
                    if (devices.length === 0) return "Not connected";
                    return devices.length === 1 ? devices[0].name : devices.length + " devices";
                }
                onToggled: BluetoothRadio.toggle()
                onClicked: root.bluetoothClicked()
            }
        }

        Row {
            spacing: 8

            ControlTile {
                icon: Notifications.doNotDisturb ? "\u{f009b}" : "\u{f009a}"
                title: "Notifications"
                active: !Notifications.doNotDisturb
                status: {
                    if (Notifications.doNotDisturb) return "Do Not Disturb";
                    const count = Notifications.history.length;
                    return count === 0 ? "Nothing new" : count + " waiting";
                }
                onToggled: Notifications.doNotDisturb = !Notifications.doNotDisturb
                onClicked: root.notificationsClicked()
            }

            ControlTile {
                icon: "\u{f0594}"
                title: "Night light"
                active: NightLight.enabled
                status: NightLight.enabled ? "On" : "Off"
                // No settings to open, so all of it is the switch
                onToggled: NightLight.toggle()
                onClicked: NightLight.toggle()
            }
        }

        PowerProfilePicker {
            width: parent.width
        }

        Row {
            width: parent.width
            spacing: 8

            ControlTile {
                width: parent.width - powerButton.width - parent.spacing
                icon: "\u{f04c5}"
                title: "System"
                status: {
                    const parts = ["CPU " + Math.round(SystemStats.cpu * 100) + "%", "RAM " + Math.round(SystemStats.memory * 100) + "%"];
                    if (SystemStats.hasTemperature) parts.push(Math.round(SystemStats.temperature) + "°");
                    return parts.join(" · ");
                }
                // Nothing to switch off, so the badge opens it too
                onToggled: root.systemClicked()
                onClicked: root.systemClicked()
            }

            PowerButton {
                id: powerButton

                width: 60
                height: 60
                icon: "\u{f0425}"
                selected: containsMouse
                onClicked: root.powerClicked()
            }
        }
    }
}
