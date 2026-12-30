pragma Singleton

import Quickshell
import Quickshell.Services.Polkit
import QtQuick

// Handles requests from apps that need an administrator's password
Singleton {
    id: root

    signal requested

    // The request being answered, or null
    readonly property var flow: agent.flow

    function submit(password: string) {
        if (flow?.isResponseRequired) flow.submit(password);
    }

    function cancel() {
        flow?.cancelAuthenticationRequest();
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            // Any administrator will do, so prefer whoever is logged in
            const user = flow.identities.find(identity => !identity.isGroup && identity.string === Quickshell.env("USER"));
            if (user) flow.selectedIdentity = user;
            root.requested();
        }
    }
}
