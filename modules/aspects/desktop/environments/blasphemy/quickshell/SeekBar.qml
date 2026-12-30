import QtQuick

MouseArea {
    id: root

    signal moved(real progress)

    property real progress: 0

    readonly property real pointed: Math.max(0, Math.min(1, mouseX / width))
    readonly property real shown: pressed ? pointed : Math.max(0, Math.min(1, progress))

    implicitHeight: 16
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onReleased: moved(pointed)

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.enabled && root.containsMouse ? 8 : 6
        radius: height / 2
        color: Theme.surface

        Rectangle {
            width: parent.width * root.shown
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }
}
