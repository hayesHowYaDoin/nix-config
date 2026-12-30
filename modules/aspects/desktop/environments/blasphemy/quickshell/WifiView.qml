import Quickshell
import Quickshell.Networking
import QtQuick

ToggleListView {
    id: root

    property var expandedNetwork: null

    title: "Wi-Fi"
    active: Wifi.enabled
    message: {
        if (!Wifi.device) return "No Wi-Fi adapter";
        if (!Wifi.enabled) return "Wi-Fi is off";
        return networks.values.length === 0 ? "Looking for networks..." : "";
    }
    onToggled: Wifi.toggle()
    onCurrentChanged: expandedNetwork = null

    // Scanning uses power, so only do it while the list is open
    Binding {
        when: Wifi.device !== null
        target: Wifi.device
        property: "scannerEnabled"
        value: root.current && Wifi.enabled
    }

    Repeater {
        // Keeps existing rows when the list is re-sorted, so a half-typed
        // password survives a scan
        model: ScriptModel {
            id: networks

            // Signal is compared in quarters, so small wobbles don't shuffle the list
            values: [...(Wifi.device?.networks.values ?? [])]
                .filter(n => n.name !== "")
                .sort((a, b) => b.connected - a.connected
                    || b.known - a.known
                    || Math.floor(b.signalStrength * 4) - Math.floor(a.signalStrength * 4)
                    || a.name.localeCompare(b.name))
        }

        ConnectionRow {
            id: row

            required property var modelData

            readonly property bool open: [WifiSecurityType.Open, WifiSecurityType.Owe].includes(modelData.security)
            readonly property bool usesPassword: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(modelData.security)
            property string error: ""

            function submit() {
                if (password.text === "") return;
                error = "";
                modelData.connectWithPsk(password.text);
                password.text = "";
                root.expandedNetwork = null;
            }

            icon: Wifi.strengthIcon(modelData.signalStrength)
            name: modelData.name
            active: modelData.connected
            failed: error !== ""
            expanded: root.expandedNetwork === modelData
            status: {
                if (modelData.state === ConnectionState.Connecting) return "Connecting...";
                if (modelData.state === ConnectionState.Disconnecting) return "Disconnecting...";
                if (modelData.connected) return "Connected";
                if (error) return error;
                if (modelData.known) return "Saved";
                return open ? "Open" : "\u{f033e}";
            }

            onClicked: {
                error = "";
                if (expanded) root.expandedNetwork = null;
                else if (modelData.connected) root.expandedNetwork = modelData;
                else if (modelData.known || open) modelData.connect();
                else if (usesPassword) root.expandedNetwork = modelData;
                else error = "Not supported";
            }

            onExpandedChanged: {
                password.text = "";
                if (expanded && !modelData.connected) password.forceActiveFocus();
            }

            Connections {
                target: row.modelData
                function onConnectionFailed(reason) {
                    const wrongPassword = reason === ConnectionFailReason.NoSecrets;
                    row.error = wrongPassword ? "Wrong password" : "Couldn't connect";
                    if (wrongPassword && row.usesPassword && root.current) root.expandedNetwork = row.modelData;
                }
            }

            PasswordField {
                id: password
                visible: !row.modelData.connected
                onAccepted: row.submit()
            }

            BarButton {
                visible: !row.modelData.connected
                text: "Join"
                onClicked: row.submit()
            }

            BarButton {
                visible: row.modelData.connected
                text: "Disconnect"
                onClicked: {
                    root.expandedNetwork = null;
                    row.modelData.disconnect();
                }
            }

            BarButton {
                visible: row.modelData.connected
                text: "Forget"
                textColor: Theme.urgent
                onClicked: {
                    root.expandedNetwork = null;
                    row.modelData.forget();
                }
            }
        }
    }
}
