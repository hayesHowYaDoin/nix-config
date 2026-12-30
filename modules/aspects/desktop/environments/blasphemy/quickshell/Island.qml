import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

PanelWindow {
    id: root

    required property var modelData

    readonly property int topMargin: 6
    readonly property bool focused: Hyprland.focusedMonitor?.name === modelData.name

    property bool pinned: false
    // The view that was opened by a click, or null for the resting behavior
    property var opened: null

    readonly property var view: {
        if (opened) return opened;
        if (Notifications.current && focused) return notification;
        if (hover.hovered || pinned) return overview;
        if (LevelMonitor.active && focused) return level;
        if (Media.announcing && focused) return track;
        return clock;
    }

    function close() {
        if (opened === calendar) stars.burst();
        opened = null;
        pinned = false;
    }

    function back() {
        if ([wifi, bluetooth, notificationList].includes(opened)) opened = controls;
        else close();
    }

    function toggleControls() {
        if (opened) close();
        else opened = controls;
    }

    // Takes the keyboard back from a password field that has gone away
    onOpenedChanged: pill.forceActiveFocus()

    screen: modelData
    anchors.top: true
    color: "transparent"

    // The window never changes size. Only the pill inside it does, and clicks
    // around the pill pass through.
    implicitWidth: 800
    implicitHeight: 460
    exclusiveZone: topMargin + clock.implicitHeight
    mask: Region { item: pill }

    // Levels and urgent notifications should show over fullscreen windows too
    WlrLayershell.layer: view === level || (view === notification && notification.urgent) ? WlrLayer.Overlay : WlrLayer.Top
    // Needed for typing passwords, and for Escape to work
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Binding {
        when: root.focused
        target: Notifications
        property: "paused"
        value: root.view === notification && hover.hovered
    }

    // Nothing left to show once the last player quits
    Connections {
        target: Media
        function onCurrentChanged() {
            if (!Media.current && root.opened === media) root.close();
        }
    }

    HyprlandFocusGrab {
        active: root.opened !== null
        windows: [root]
        onCleared: root.close()
    }

    RectangularShadow {
        anchors.fill: pill
        radius: pill.radius
        offset.y: 2
        blur: 12
        color: Qt.rgba(0, 0, 0, 0.4)
    }

    Rectangle {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.topMargin
        width: root.view.implicitWidth
        height: root.view.implicitHeight
        radius: Math.min(height / 2, 20)
        color: Theme.background
        clip: true

        // The same curve as easeOutQuint in animations.nix: fast, no bounce
        Behavior on width {
            NumberAnimation { duration: 350; easing.type: Easing.OutQuint }
        }
        Behavior on height {
            NumberAnimation { duration: 350; easing.type: Easing.OutQuint }
        }

        focus: true
        Keys.onEscapePressed: root.back()

        HoverHandler {
            id: hover
        }

        // Clicks that miss every button
        MouseArea {
            anchors.fill: parent
            enabled: root.view === overview
            onClicked: root.pinned = !root.pinned
        }

        ClockView {
            id: clock
            current: root.view === this
        }

        OverviewView {
            id: overview
            current: root.view === this
            onClockClicked: root.opened = calendar
            onControlsClicked: root.opened = controls
            onMediaClicked: root.opened = media
        }

        LevelView {
            id: level
            current: root.view === this
        }

        TrackView {
            id: track
            current: root.view === this
        }

        MediaView {
            id: media
            current: root.view === this
        }

        CalendarView {
            id: calendar
            current: root.view === this
        }

        ControlCenterView {
            id: controls
            current: root.view === this
            onWifiClicked: root.opened = wifi
            onBluetoothClicked: root.opened = bluetooth
            onNotificationsClicked: root.opened = notificationList
        }

        WifiView {
            id: wifi
            current: root.view === this
            onBack: root.back()
        }

        BluetoothView {
            id: bluetooth
            current: root.view === this
            onBack: root.back()
        }

        NotificationListView {
            id: notificationList
            current: root.view === this
            onBack: root.back()
        }

        NotificationView {
            id: notification
            current: root.view === this
        }
    }

    StarBurst {
        id: stars

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.topMargin
        width: calendar.implicitWidth
        height: calendar.implicitHeight
    }
}
