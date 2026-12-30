import Quickshell
import Quickshell.Widgets
import QtQuick

// The notification's picture, else the app's icon, else its first letter
ClippingRectangle {
    id: root

    property string image
    property string appIcon
    property string appName
    property bool urgent: false

    implicitWidth: 40
    implicitHeight: 40
    radius: 12
    color: picture.visible ? "transparent" : (urgent ? Theme.urgent : Theme.surface)

    Text {
        anchors.centerIn: parent
        visible: !picture.visible
        text: (root.appName || "?").charAt(0).toUpperCase()
        color: root.urgent ? Theme.background : Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: 18
        font.bold: true
    }

    Image {
        id: picture

        anchors.fill: parent
        visible: status === Image.Ready
        source: root.image || (root.appIcon && Quickshell.iconPath(root.appIcon, true))
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
