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

        function toggleControls(): void {
            islands.instances.find(island => island.focused)?.toggleControls();
        }
    }
}
