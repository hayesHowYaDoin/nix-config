import Quickshell.Io
import QtQuick

MouseArea {
    id: root

    required property var entry
    property bool selected: false

    readonly property bool isImage: entry.format !== ""

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Qt.alpha(Theme.text, root.selected ? 0.1 : 0)
    }

    // Read straight into the picture, so that no copies are left in files
    Process {
        running: root.isImage
        command: ["sh", "-c", 'id=$1; shift; "$@" decode "$id" | base64 -w 0', "sh", root.entry.id, ...Clipboard.cliphist]
        stdout: StdioCollector {
            onStreamFinished: thumbnail.source = "data:image/" + root.entry.format + ";base64," + text
        }
    }

    Image {
        id: thumbnail

        x: 12
        anchors.verticalCenter: parent.verticalCenter
        visible: root.isImage
        width: visible ? 48 : 0
        height: parent.height - 10
        sourceSize: Qt.size(96, 96)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        cache: false
    }

    Text {
        anchors {
            left: thumbnail.right
            right: parent.right
            leftMargin: root.isImage ? 12 : 0
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: root.entry.text
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
        color: root.isImage ? Theme.muted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
