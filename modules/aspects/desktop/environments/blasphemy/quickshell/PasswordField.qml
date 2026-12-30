import QtQuick

Rectangle {
    property alias text: input.text
    property string placeholder: "Password"

    signal accepted

    function forceActiveFocus() {
        input.forceActiveFocus();
    }

    implicitWidth: 230
    implicitHeight: 32
    radius: 8
    color: Theme.surface
    border.width: 1
    border.color: input.activeFocus ? Theme.accent : "transparent"

    TextInput {
        id: input

        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 10
        }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        echoMode: TextInput.Password
        color: Theme.text
        selectionColor: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        onAccepted: parent.accepted()
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        visible: input.text === ""
        text: parent.placeholder
        textFormat: Text.PlainText
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
