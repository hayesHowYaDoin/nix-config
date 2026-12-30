import QtQuick

// The round badge switches the thing on or off, and the rest opens its settings
MouseArea {
    id: root

    signal toggled

    property string icon
    property string title
    property string status
    property bool active: false

    implicitWidth: 184
    implicitHeight: 60
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: root.containsMouse ? Qt.tint(Theme.surface, Qt.alpha(Theme.text, 0.06)) : Theme.surface
    }

    Rectangle {
        id: badge

        anchors {
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
        width: 36
        height: 36
        radius: 18
        color: root.active ? Theme.accent : Qt.alpha(Theme.text, 0.1)

        Behavior on color {
            ColorAnimation { duration: 120 }
        }

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: root.active ? Theme.background : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 18
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }

    Column {
        anchors {
            left: badge.right
            right: parent.right
            leftMargin: 10
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }

        Text {
            text: root.title
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.status
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }
}
