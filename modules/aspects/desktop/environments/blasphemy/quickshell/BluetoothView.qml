import Quickshell
import Quickshell.Bluetooth
import QtQuick

ToggleListView {
    id: root

    property var expandedDevice: null

    title: "Bluetooth"
    active: BluetoothRadio.enabled
    message: {
        if (!BluetoothRadio.adapter) return "No Bluetooth adapter";
        if (!BluetoothRadio.enabled) return "Bluetooth is off";
        return devices.values.length === 0 ? "Looking for devices..." : "";
    }
    onToggled: BluetoothRadio.toggle()
    onCurrentChanged: expandedDevice = null

    // Scanning uses power and can make audio stutter, so only do it while the list is open
    Binding {
        when: BluetoothRadio.adapter !== null
        target: BluetoothRadio.adapter
        property: "discovering"
        value: root.current && BluetoothRadio.enabled
    }

    Repeater {
        model: ScriptModel {
            id: devices

            // Nearby devices that don't share a name only show an address, which
            // isn't useful to pick from
            values: [...(BluetoothRadio.adapter?.devices.values ?? [])]
                .filter(d => d.paired || d.deviceName !== "")
                .sort((a, b) => b.connected - a.connected
                    || b.paired - a.paired
                    || a.name.localeCompare(b.name))
        }

        ConnectionRow {
            id: row

            required property var modelData

            // Set while pairing from here, so that it connects once paired
            property bool connectWhenPaired: false
            property string error: ""

            icon: {
                const kind = modelData.icon;
                if (kind.startsWith("audio")) return "\u{f02cb}";
                if (kind === "input-mouse") return "\u{f037d}";
                if (kind === "input-keyboard") return "\u{f030c}";
                if (kind === "input-gaming") return "\u{f02b4}";
                if (kind === "phone") return "\u{f011c}";
                return "\u{f00af}";
            }
            name: modelData.name
            active: modelData.connected
            failed: error !== ""
            expanded: root.expandedDevice === modelData
            status: {
                if (modelData.pairing) return "Pairing...";
                if (modelData.state === BluetoothDeviceState.Connecting) return "Connecting...";
                if (modelData.state === BluetoothDeviceState.Disconnecting) return "Disconnecting...";
                if (modelData.connected)
                    return modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : "Connected";
                if (error) return error;
                return modelData.paired ? "Paired" : "";
            }

            onClicked: {
                error = "";
                if (expanded) root.expandedDevice = null;
                else if (modelData.connected) root.expandedDevice = modelData;
                else if (modelData.pairing) {
                    connectWhenPaired = false;
                    modelData.cancelPair();
                }
                else if (modelData.paired) modelData.connect();
                else {
                    connectWhenPaired = true;
                    modelData.pair();
                }
            }

            // Leaves a moment for the device to be reported as paired
            Timer {
                id: pairingCheck
                interval: 500
                onTriggered: {
                    if (!row.connectWhenPaired || row.modelData.paired || row.modelData.pairing) return;
                    row.connectWhenPaired = false;
                    row.error = "Couldn't pair";
                }
            }

            Connections {
                target: row.modelData
                function onPairingChanged() {
                    if (!row.modelData.pairing) pairingCheck.restart();
                }
                function onPairedChanged() {
                    if (!row.modelData.paired || !row.connectWhenPaired) return;
                    row.connectWhenPaired = false;
                    // Lets it reconnect by itself later
                    row.modelData.trusted = true;
                    row.modelData.connect();
                }
            }

            BarButton {
                text: "Disconnect"
                onClicked: {
                    root.expandedDevice = null;
                    row.modelData.disconnect();
                }
            }

            BarButton {
                text: "Forget"
                textColor: Theme.urgent
                onClicked: {
                    root.expandedDevice = null;
                    row.modelData.forget();
                }
            }
        }
    }
}
