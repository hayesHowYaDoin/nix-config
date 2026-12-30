import QtQuick
import QtQuick.Layouts

// A titled list with a back button and an on/off switch. Rows go inside it.
IslandView {
    id: root

    default property alias rows: list.data

    signal back
    signal toggled

    property string title
    property bool active: false
    // Shown in place of the rows when it isn't empty
    property string message

    implicitWidth: 340
    implicitHeight: header.height + 28 + (message ? 48 : Math.min(list.implicitHeight, 300))

    RowLayout {
        id: header

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 10
        }
        height: 32

        BarButton {
            text: "\u{f0141}"
            onClicked: root.back()
        }

        Text {
            Layout.fillWidth: true
            text: root.title
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        ToggleSwitch {
            Layout.rightMargin: 6
            checked: root.active
            onClicked: root.toggled()
        }
    }

    Text {
        anchors {
            top: header.bottom
            left: parent.left
            right: parent.right
        }
        height: 48
        visible: root.message !== ""
        text: root.message
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Flickable {
        anchors {
            top: header.bottom
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 8
        }
        visible: root.message === ""
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: list
            width: parent.width
        }
    }
}
