import Quickshell
import Quickshell.Hyprland
import QtQuick

// A popup that opens below its anchor item. It wipes in from the top, and
// bursts into stars when closed.
PopupWindow {
    id: root

    // Children of a WipePopup are placed inside the panel
    default property alias content: panel.data

    property int panelWidth: 400
    property int panelHeight: 400

    // Transparent space at the sides and bottom for stars to drift into
    property int spread: 60

    property bool closing: false

    function open() {
        closeAnimation.stop();
        closing = false;
        wipe.opacity = 1;
        wipe.height = 0;
        visible = true;
        openAnimation.restart();
    }

    function close() {
        if (!visible || closing) return;
        openAnimation.stop();
        closing = true;
        closeAnimation.restart();
    }

    function toggle() {
        if (visible && !closing) close();
        else open();
    }

    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -8
    implicitWidth: panelWidth + spread * 2
    implicitHeight: panelHeight + spread
    color: "transparent"

    // Clicks in the transparent space, or on a closing popup, pass through
    mask: Region {
        item: root.closing ? null : wipe
    }

    // Closes on a click outside. The bar is included so that clicking the
    // anchor item reaches its own handler instead.
    HyprlandFocusGrab {
        // Not `visible`: that is true before the window exists, and a grab started
        // then treats clicks inside the popup as outside
        active: root.backingWindowVisible && !root.closing
        windows: [root, root.anchor.item?.QsWindow.window ?? null].filter(w => w)
        onCleared: root.close()
    }

    NumberAnimation {
        id: openAnimation

        target: wipe
        property: "height"
        from: 0
        to: root.panelHeight
        duration: 200
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: closeAnimation

        ScriptAction { script: stars.burst() }
        NumberAnimation {
            target: wipe
            property: "opacity"
            to: 0
            duration: 200
        }
        // Lets the last stars burn out
        PauseAnimation { duration: stars.duration * 1.4 }
        ScriptAction {
            script: {
                root.visible = false;
                root.closing = false;
            }
        }
    }

    Item {
        id: wipe

        x: root.spread
        width: root.panelWidth
        clip: true

        // Fixed size, so the wipe reveals it instead of squashing it
        Rectangle {
            width: root.panelWidth
            height: root.panelHeight
            radius: 10
            color: Qt.alpha(Theme.background, 0.8)

            Rectangle {
                id: panel

                anchors.fill: parent
                anchors.margins: 8
                radius: 10
                color: Qt.tint(Theme.surface, Qt.alpha(Theme.accent, 0.15))
            }
        }
    }

    StarBurst {
        id: stars

        x: root.spread
        width: root.panelWidth
        height: root.panelHeight
        running: root.closing
    }
}
