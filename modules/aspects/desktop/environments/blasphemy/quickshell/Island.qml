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
    // The view that Escape and the back button return to, if any
    property var previous: null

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
        previous = null;
        pinned = false;
    }

    // Opens a view from within another, so that going back returns there
    function show(view) {
        previous = opened;
        opened = view;
    }

    function back() {
        if (previous) {
            opened = previous;
            previous = null;
        } else close();
    }

    // For keybinds, which open a view directly
    function toggle(view) {
        if (opened === view) {
            close();
            return;
        }
        previous = null;
        opened = view;
    }

    function toggleControls() {
        toggle(controls);
    }

    function toggleLauncher() {
        toggle(launcher);
    }

    function toggleClipboard() {
        toggle(clipboard);
    }

    function askPassword() {
        previous = null;
        opened = authorization;
    }

    function togglePower() {
        toggle(power);
    }

    // Also takes the keyboard back from a text field that has gone away
    onOpenedChanged: (opened?.focusItem ?? pill).forceActiveFocus()

    screen: modelData
    anchors.top: true
    color: "transparent"

    // The window never changes size. Only the pill inside it does, and clicks
    // around the pill pass through.
    implicitWidth: 800 * Theme.scale
    implicitHeight: 560 * Theme.scale
    // The same space below the pill as above it. Hyprland adds its own gap to
    // this, so leave that much out.
    exclusiveZone: Math.max(0, topMargin + Math.round(clock.implicitHeight * Theme.scale) + topMargin - WindowGap.top)
    mask: Region {
        x: Math.floor((root.width - width) / 2)
        y: root.topMargin
        width: Math.ceil(pill.width * Theme.scale)
        height: Math.ceil(pill.height * Theme.scale)
    }

    // Levels, urgent notifications and anything opened by a keybind should show
    // over fullscreen windows too
    WlrLayershell.layer: opened || view === level || (view === notification && notification.urgent) ? WlrLayer.Overlay : WlrLayer.Top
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

    // Closes once a request is over, however it ended
    Connections {
        target: Authorization
        function onFlowChanged() {
            if (!Authorization.flow && root.opened === authorization) root.close();
        }
    }

    HyprlandFocusGrab {
        active: root.opened !== null
        windows: [root]
        onCleared: root.close()
    }

    RectangularShadow {
        anchors.fill: pill
        scale: Theme.scale
        transformOrigin: Item.Top
        radius: pill.radius
        offset.y: 2
        blur: 12
        color: Qt.rgba(0, 0, 0, 0.4)
    }

    Rectangle {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.topMargin
        scale: Theme.scale
        transformOrigin: Item.Top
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
        // Lets views handle keys of their own
        Keys.forwardTo: [root.view]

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
            onClockClicked: root.show(calendar)
            onControlsClicked: root.show(controls)
            onMediaClicked: root.show(media)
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
            onWifiClicked: root.show(wifi)
            onBluetoothClicked: root.show(bluetooth)
            onNotificationsClicked: root.show(notificationList)
            onSystemClicked: root.show(system)
            onPowerClicked: root.show(power)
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

        PowerView {
            id: power
            current: root.view === this
            onChosen: root.close()
        }

        SystemView {
            id: system
            current: root.view === this
        }

        AuthorizationView {
            id: authorization
            current: root.view === this
        }

        LauncherView {
            id: launcher
            current: root.view === this
            onChosen: root.close()
        }

        ClipboardView {
            id: clipboard
            current: root.view === this
            onChosen: root.close()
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
        scale: Theme.scale
        transformOrigin: Item.Top
        width: calendar.implicitWidth
        height: calendar.implicitHeight
    }
}
