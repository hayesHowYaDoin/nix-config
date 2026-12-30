import QtQuick

// One of the island's faces. The island takes the implicit size of whichever
// view is current, and the others fade out.
Item {
    property bool current: false

    anchors.horizontalCenter: parent?.horizontalCenter
    width: implicitWidth
    height: implicitHeight
    opacity: current ? 1 : 0
    visible: opacity > 0
    enabled: current

    Behavior on opacity {
        NumberAnimation { duration: 150 }
    }
}
