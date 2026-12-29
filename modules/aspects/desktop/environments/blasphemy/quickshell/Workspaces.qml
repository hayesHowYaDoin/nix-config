import Quickshell.Hyprland
import QtQuick

Row {
    Repeater {
        model: Hyprland.workspaces

        MouseArea {
            id: button

            required property var modelData

            // Special workspaces, such as a scratchpad, have negative ids
            visible: modelData.id > 0
            width: 28
            height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: modelData.activate()

            Text {
                anchors.centerIn: parent
                text: button.modelData.name
                color: button.modelData.focused ? Theme.accent : Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
