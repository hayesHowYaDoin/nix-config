import QtQuick

IslandView {
    id: root

    signal wifiClicked
    signal bluetoothClicked
    signal notificationsClicked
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
            width: parent.width
            spacing: 8

            ControlTile {
                width: parent.width - powerButton.width - parent.spacing
                icon: Notifications.doNotDisturb ? "\u{f009b}" : "\u{f009a}"
                title: "Notifications"
                active: !Notifications.doNotDisturb
                status: {
                    const count = Notifications.history.length;
                    const waiting = count === 0 ? "Nothing new" : count + " waiting";
                    return Notifications.doNotDisturb ? "Do Not Disturb · " + waiting : waiting;
                }
                onToggled: Notifications.doNotDisturb = !Notifications.doNotDisturb
                onClicked: root.notificationsClicked()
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
