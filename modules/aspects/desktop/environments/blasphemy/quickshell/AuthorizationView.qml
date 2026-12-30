import QtQuick

IslandView {
    id: root

    readonly property var flow: Authorization.flow
    readonly property bool waiting: flow?.isResponseRequired ?? false

    // Copies, so the text is still there while the island shrinks away
    property string message
    property string action

    readonly property string status: {
        if (!flow) return "";
        if (!waiting) return "Checking...";
        if (flow.supplementaryMessage) return flow.supplementaryMessage;
        return flow.failed ? "Wrong password, try again" : "";
    }

    function submit() {
        if (field.text === "" || !waiting) return;
        Authorization.submit(field.text);
        field.text = "";
    }

    onFlowChanged: {
        field.text = "";
        if (!flow) return;
        message = flow.message;
        action = flow.actionId;
    }

    // However it was closed, a request that's still open has been turned down
    onCurrentChanged: {
        field.text = "";
        if (!current) Authorization.cancel();
    }

    focusItem: field
    implicitWidth: 400
    implicitHeight: content.implicitHeight + 32

    Text {
        id: icon

        x: 18
        y: 16
        text: "\u{f033e}"
        color: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: 26
    }

    Column {
        id: content

        anchors {
            left: icon.right
            right: parent.right
            top: parent.top
            leftMargin: 16
            rightMargin: 18
            topMargin: 16
        }
        spacing: 10

        Column {
            width: parent.width
            spacing: 3

            Text {
                width: parent.width
                text: root.message
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 6
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
            }

            // Unlike the message, an app can't word this however it likes
            Text {
                width: parent.width
                text: root.action
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }

        PasswordField {
            id: field

            width: parent.width
            placeholder: "Password for " + (root.flow?.selectedIdentity?.string ?? "")
            onAccepted: root.submit()
        }

        Item {
            width: parent.width
            height: buttons.height

            Text {
                anchors {
                    left: parent.left
                    right: buttons.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                text: root.status
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.waiting ? Theme.urgent : Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            Row {
                id: buttons

                anchors.right: parent.right

                BarButton {
                    text: "Cancel"
                    textColor: Theme.muted
                    onClicked: Authorization.cancel()
                }

                BarButton {
                    text: "Allow"
                    textColor: Theme.accent
                    onClicked: root.submit()
                }
            }
        }
    }
}
