import QtQuick

Item {
    id: root

    property string icon
    property string title
    property string detail
    property string value
    property var history: []
    property bool alarming: false

    readonly property color color: alarming ? Theme.urgent : Theme.accent

    implicitWidth: 400
    implicitHeight: 44

    Text {
        id: iconLabel

        anchors.verticalCenter: parent.verticalCenter
        width: 28
        text: root.icon
        color: root.color
        font.family: Theme.fontFamily
        font.pixelSize: 20
    }

    Column {
        id: labels

        anchors {
            left: iconLabel.right
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }
        width: 104

        Text {
            text: root.title
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Text {
            visible: text !== ""
            text: root.detail
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }

    HistoryGraph {
        anchors {
            left: labels.right
            right: valueLabel.left
            top: parent.top
            bottom: parent.bottom
            leftMargin: 8
            rightMargin: 8
            topMargin: 6
            bottomMargin: 6
        }
        values: root.history
        samples: SystemStats.samples
        color: root.color
    }

    Text {
        id: valueLabel

        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        // Wide enough for "99.9 MB/s", so the graph doesn't shift as digits change
        width: 86
        horizontalAlignment: Text.AlignRight
        text: root.value
        color: root.alarming ? Theme.urgent : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: 15
        font.bold: true
    }
}
