import QtQuick

MouseArea {
    id: root

    required property var app
    property bool selected: false

    implicitHeight: 40
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Qt.alpha(Theme.text, root.selected ? 0.1 : 0)
    }

    AppAvatar {
        id: avatar

        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        height: 26
        radius: 6
        appIcon: root.app?.icon ?? ""
        appName: root.app?.name ?? ""
    }

    Text {
        id: name

        anchors {
            left: avatar.right
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
        width: Math.min(implicitWidth, root.width - x - 12)
        text: root.app?.name ?? ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Text {
        anchors {
            left: name.right
            right: parent.right
            margins: 12
            verticalCenter: parent.verticalCenter
        }
        text: root.app?.genericName ?? ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignRight
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
    }
}
