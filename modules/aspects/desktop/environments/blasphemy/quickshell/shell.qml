import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    id: root

    function focusedIsland(): var {
        return islands.instances.find(island => island.focused) ?? islands.instances[0];
    }

    Variants {
        id: islands

        model: Quickshell.screens
        Island {}
    }

    Connections {
        target: Authorization
        function onRequested() {
            root.focusedIsland()?.askPassword();
        }
    }

    // Called by keybinds, see quickshell.nix
    IpcHandler {
        target: "island"

        function toggleLauncher(): void {
            root.focusedIsland()?.toggleLauncher();
        }

        function toggleClipboard(): void {
            root.focusedIsland()?.toggleClipboard();
        }

        function togglePower(): void {
            root.focusedIsland()?.togglePower();
        }

        function toggleControls(): void {
            root.focusedIsland()?.toggleControls();
        }
    }
}
