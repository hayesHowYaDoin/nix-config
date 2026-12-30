import Quickshell
import QtQuick

ToggleListView {
    title: "Notifications"
    active: !Notifications.doNotDisturb
    message: Notifications.history.length === 0 ? "Nothing new" : ""
    onToggled: Notifications.doNotDisturb = !Notifications.doNotDisturb
    // No need to announce what can be seen in the list
    onCurrentChanged: if (current) Notifications.hideCurrent()

    Repeater {
        model: ScriptModel {
            values: Notifications.history
        }

        NotificationRow {
            required property var modelData

            notification: modelData
            width: parent?.width ?? 0
        }
    }

    BarButton {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Clear all"
        textColor: Theme.accent
        onClicked: Notifications.clear()
    }
}
