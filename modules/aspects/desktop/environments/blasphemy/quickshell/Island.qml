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
    property bool calendarOpen: false

    readonly property var view: {
        if (calendarOpen) return calendar;
        if (hover.hovered || pinned) return overview;
        if (LevelMonitor.active && focused) return level;
        return clock;
    }

    function closeCalendar() {
        if (!calendarOpen) return;
        calendarOpen = false;
        pinned = false;
        stars.burst();
    }

    screen: modelData
    anchors.top: true
    color: "transparent"

    // The window never changes size. Only the pill inside it does, and clicks
    // around the pill pass through.
    implicitWidth: 800
    implicitHeight: 460
    exclusiveZone: topMargin + clock.implicitHeight
    mask: Region { item: pill }

    // Levels should show over fullscreen windows too
    WlrLayershell.layer: view === level ? WlrLayer.Overlay : WlrLayer.Top

    HyprlandFocusGrab {
        active: root.calendarOpen
        windows: [root]
        onCleared: root.closeCalendar()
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
            onClockClicked: root.calendarOpen = true
        }

        LevelView {
            id: level
            current: root.view === this
        }

        CalendarView {
            id: calendar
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
