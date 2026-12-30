import QtQuick

MouseArea {
    property bool checked: false

    implicitWidth: 36
    implicitHeight: 20
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: parent.checked ? Theme.accent : Theme.surface

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Rectangle {
        x: parent.checked ? parent.width - width - 3 : 3
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: parent.checked ? Theme.background : Theme.muted

        Behavior on x {
            NumberAnimation { duration: 120 }
        }
    }
}
