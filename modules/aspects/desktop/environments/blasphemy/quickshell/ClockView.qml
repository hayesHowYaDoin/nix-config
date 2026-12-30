import QtQuick

IslandView {
    implicitWidth: label.implicitWidth + 32 + (dot.visible ? 12 : 0)
    implicitHeight: 32

    Rectangle {
        id: dot

        anchors {
            left: parent.left
            leftMargin: 14
            verticalCenter: parent.verticalCenter
        }
        visible: Notifications.history.length > 0
        width: 6
        height: 6
        radius: 3
        color: Notifications.doNotDisturb ? Theme.muted : Theme.accent
    }

    Text {
        id: label

        anchors {
            right: parent.right
            rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        text: Time.brief
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: true
    }
}
