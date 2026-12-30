import Quickshell
import QtQuick

IslandView {
    id: root

    // Sent just before an action runs
    signal chosen

    readonly property var actions: [
        // hypridle responds to this by starting hyprlock
        { icon: "\u{f033e}", label: "Lock", command: ["loginctl", "lock-session"] },
        // hypridle locks before sleeping
        { icon: "\u{f0904}", label: "Suspend", command: ["systemctl", "suspend"] },
        { icon: "\u{f0343}", label: "Log out", command: ["hyprctl", "dispatch", "hl.dsp.exit()"], confirm: true },
        { icon: "\u{f0709}", label: "Reboot", command: ["systemctl", "reboot"], confirm: true },
        { icon: "\u{f0425}", label: "Shut down", command: ["systemctl", "poweroff"], confirm: true }
    ]

    property int selected: 0
    property bool confirming: false
    property real askedAt: 0

    function select(index: int) {
        if (index === selected) return;
        selected = index;
        confirming = false;
    }

    function activate() {
        const action = actions[selected];
        if (action.confirm && !confirming) {
            confirming = true;
            askedAt = Date.now();
            confirmTimer.restart();
            return;
        }
        // A double click shouldn't count as confirming
        if (action.confirm && Date.now() - askedAt < 500) return;
        chosen();
        Quickshell.execDetached(action.command);
    }

    onCurrentChanged: {
        selected = 0;
        confirming = false;
    }

    implicitWidth: buttons.implicitWidth + 24
    implicitHeight: buttons.implicitHeight + 24

    Keys.onPressed: event => {
        const count = actions.length;
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) select((selected + count - 1) % count);
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) select((selected + 1) % count);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            // Holding Enter shouldn't count as confirming either
            if (!event.isAutoRepeat) activate();
        } else return;
        event.accepted = true;
    }

    Timer {
        id: confirmTimer
        interval: 4000
        onTriggered: root.confirming = false
    }

    Row {
        id: buttons

        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.actions

            PowerButton {
                required property var modelData
                required property int index

                icon: modelData.icon
                label: modelData.label
                selected: root.selected === index
                confirming: selected && root.confirming
                onEntered: root.select(index)
                onClicked: {
                    root.select(index);
                    root.activate();
                }
            }
        }
    }
}
