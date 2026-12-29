import Quickshell.Hyprland
import QtQuick

Row {
    Repeater {
        model: Hyprland.workspaces

        BarButton {
            required property var modelData

            // Special workspaces, such as a scratchpad, have negative ids
            visible: modelData.id > 0
            height: parent.height
            text: modelData.name
            textColor: modelData.focused ? Theme.accent : Theme.muted

            onClicked: modelData.activate()
        }
    }
}
