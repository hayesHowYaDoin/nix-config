import QtQuick

MouseArea {
    id: root

    property string icon
    property string label
    property bool selected: false
    // Waiting for a second press
    property bool confirming: false

    implicitWidth: 84
    implicitHeight: 76
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: {
            if (root.confirming) return Theme.urgent;
            return root.selected ? Qt.tint(Theme.surface, Qt.alpha(Theme.text, 0.1)) : Theme.surface;
        }

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            color: root.confirming ? Theme.background : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 22
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: text !== ""
            text: root.confirming ? "Confirm" : root.label
            color: root.confirming ? Theme.background : Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: root.confirming
        }
    }
}
