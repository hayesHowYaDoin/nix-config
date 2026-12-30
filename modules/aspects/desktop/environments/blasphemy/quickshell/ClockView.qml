import QtQuick

IslandView {
    implicitWidth: content.implicitWidth + 32
    implicitHeight: 32

    Row {
        id: content

        anchors.centerIn: parent
        spacing: 8

        // Unread notifications
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.history.length > 0
            width: 6
            height: 6
            radius: 3
            color: Notifications.doNotDisturb ? Theme.muted : Theme.accent
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Time.brief
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Equalizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: Media.playing
        }
    }
}
