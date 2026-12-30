import QtQuick

// One network or device. Anything nested inside is shown below it when expanded.
Column {
    id: root

    default property alias details: detailArea.data

    signal clicked

    property string icon
    property string name
    property string status
    property bool active: false
    property bool failed: false
    property bool expanded: false

    width: parent?.width ?? 0

    MouseArea {
        id: main

        width: parent.width
        height: 40
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Qt.alpha(Theme.text, main.containsMouse ? 0.08 : 0)
        }

        Text {
            id: iconLabel

            // Icons vary in width, so this keeps the names lined up
            width: 18
            horizontalAlignment: Text.AlignHCenter

            anchors {
                left: parent.left
                leftMargin: 10
                verticalCenter: parent.verticalCenter
            }
            text: root.icon
            color: root.active ? Theme.accent : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 16
        }

        Text {
            anchors {
                left: iconLabel.right
                right: statusLabel.left
                leftMargin: 10
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            text: root.name
            // Network and device names come from strangers, so never parse them as markup
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: root.active ? Theme.accent : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: root.active
        }

        Text {
            id: statusLabel

            anchors {
                right: parent.right
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            text: root.status
            color: root.failed ? Theme.urgent : Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }

    Row {
        id: detailArea

        visible: root.expanded
        x: 10
        topPadding: 4
        bottomPadding: 8
        spacing: 8
    }
}
