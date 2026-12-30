import Quickshell.Widgets
import QtQuick

ClippingRectangle {
    id: root

    property string source

    implicitWidth: 36
    implicitHeight: 36
    radius: 10
    color: Theme.surface

    Text {
        anchors.centerIn: parent
        visible: picture.status !== Image.Ready
        text: "\u{f075a}"
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: root.height / 2
    }

    Image {
        id: picture

        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(256, 256)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
