import QtQuick

MouseArea {
    id: root

    required property var notification

    readonly property date arrival: Notifications.arrivals[notification?.id] ?? new Date(NaN)

    implicitHeight: Math.max(avatar.height, content.implicitHeight) + 20
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Notifications.activate(notification)

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Qt.alpha(Theme.text, root.containsMouse || dismiss.containsMouse ? 0.08 : 0)
    }

    AppAvatar {
        id: avatar

        x: 10
        y: 10
        width: 32
        height: 32
        radius: 10
        image: root.notification?.image ?? ""
        appIcon: root.notification?.appIcon ?? ""
        appName: root.notification?.appName ?? ""
        urgent: Notifications.isUrgent(root.notification)
    }

    Column {
        id: content

        anchors {
            left: avatar.right
            right: dismiss.left
            top: parent.top
            leftMargin: 10
            topMargin: 10
        }

        Text {
            width: parent.width
            text: {
                const time = isNaN(root.arrival) ? "" : " · " + Qt.formatTime(root.arrival, "h:mm AP");
                return (root.notification?.appName ?? "") + time;
            }
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }

        Text {
            width: parent.width
            text: root.notification?.summary ?? ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Text {
            width: parent.width
            visible: text !== ""
            text: root.notification?.body.trim() ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }

    BarButton {
        id: dismiss

        anchors {
            right: parent.right
            top: parent.top
            margins: 4
        }
        text: "\u{f0156}"
        textColor: Theme.muted
        onClicked: root.notification.dismiss()
    }
}
