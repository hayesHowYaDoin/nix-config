import Quickshell
import Quickshell.Io

ShellRoot {
    Variants {
        id: islands

        model: Quickshell.screens
        Island {}
    }

    // Called by keybinds, see quickshell.nix
    IpcHandler {
        target: "island"

        function toggleLauncher(): void {
            islands.instances.find(island => island.focused)?.toggleLauncher();
        }

        function togglePower(): void {
            islands.instances.find(island => island.focused)?.togglePower();
        }

        function toggleControls(): void {
            islands.instances.find(island => island.focused)?.toggleControls();
        }
    }
}
