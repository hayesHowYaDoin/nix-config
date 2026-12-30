import QtQuick

IslandView {
    id: root

    readonly property var notification: Notifications.current
    readonly property int others: Notifications.pending.length - 1

    // Copies, so the text is still there while the island shrinks away
    property string summary
    property string body
    property string appName
    property string appIcon
    property string image
    property bool urgent
    property var actions: []

    function refresh() {
        if (!notification) return;
        summary = notification.summary;
        body = notification.body.trim();
        appName = notification.appName;
        appIcon = notification.appIcon;
        image = notification.image;
        urgent = Notifications.isUrgent(notification);
        actions = notification.actions.filter(a => a.identifier !== "default" && a.text !== "").slice(0, 3);
    }

    onNotificationChanged: refresh()

    implicitWidth: 380
    implicitHeight: Math.max(avatar.height, content.implicitHeight) + 28

    // Apps can update a notification that's already showing
    Connections {
        target: root.notification
        function onSummaryChanged() { root.refresh() }
        function onBodyChanged() { root.refresh() }
        function onImageChanged() { root.refresh() }
        function onUrgencyChanged() { root.refresh() }
        function onActionsChanged() { root.refresh() }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.notification) Notifications.activate(root.notification)
    }

    AppAvatar {
        id: avatar

        x: 14
        y: 14
        image: root.image
        appIcon: root.appIcon
        appName: root.appName
        urgent: root.urgent
    }

    Column {
        id: content

        anchors {
            left: avatar.right
            right: parent.right
            top: parent.top
            leftMargin: 12
            rightMargin: 16
            topMargin: 14
        }
        spacing: 2

        Text {
            width: parent.width
            text: root.appName + (root.others > 0 ? "  +" + root.others + " more" : "")
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }

        Text {
            width: parent.width
            text: root.summary
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: root.urgent ? Theme.urgent : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Text {
            width: parent.width
            visible: text !== ""
            text: root.body
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        Row {
            visible: root.actions.length > 0
            topPadding: 4
            leftPadding: -8

            Repeater {
                model: root.actions

                BarButton {
                    required property var modelData

                    text: modelData?.text ?? ""
                    textColor: Theme.accent
                    onClicked: {
                        const notification = root.notification;
                        modelData.invoke();
                        if (notification?.tracked) notification.dismiss();
                    }
                }
            }
        }
    }
}
