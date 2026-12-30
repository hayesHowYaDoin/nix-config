import QtQuick

MouseArea {
    property alias text: label.text
    property alias textColor: label.color
    property alias fontSize: label.font.pixelSize
    property int padding: 8

    id: root

    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    implicitWidth: label.implicitWidth + padding * 2
    implicitHeight: label.implicitHeight + padding * 2

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: Qt.alpha(Theme.text, root.containsMouse ? 0.12 : 0.0)

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Text {
        id: label

        anchors.centerIn: parent
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
