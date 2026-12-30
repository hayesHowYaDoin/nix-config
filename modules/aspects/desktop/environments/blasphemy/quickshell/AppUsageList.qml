import Quickshell
import QtQuick

Column {
    id: root

    readonly property int columnWidth: 72

    function formatMemory(bytes: real): string {
        const megabytes = bytes / (1024 * 1024);
        return megabytes >= 1024 ? (megabytes / 1024).toFixed(1) + " GB" : Math.round(megabytes) + " MB";
    }

    component Cell: Text {
        anchors.verticalCenter: parent?.verticalCenter
        width: root.columnWidth
        horizontalAlignment: Text.AlignRight
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }

    component Heading: Cell {
        id: heading

        property bool chosen: false
        signal clicked

        color: chosen ? Theme.accent : Theme.muted
        font.bold: chosen

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: heading.clicked()
        }
    }

    // Clicking a heading sorts by it
    Item {
        width: parent.width
        height: 26

        Cell {
            horizontalAlignment: Text.AlignLeft
            text: "Apps"
            color: Theme.muted
        }

        Row {
            anchors.right: parent.right
            height: parent.height

            Heading {
                text: "CPU"
                chosen: !RunningApps.byMemory
                onClicked: RunningApps.byMemory = false
            }

            Heading {
                text: "Memory"
                chosen: RunningApps.byMemory
                onClicked: RunningApps.byMemory = true
            }
        }
    }

    Repeater {
        // A fixed number of rows, so the island doesn't change size
        model: 5

        Item {
            id: row

            required property int index
            readonly property var app: RunningApps.top[index] ?? null

            width: root.width
            height: 26

            Cell {
                width: row.width - root.columnWidth * 2
                horizontalAlignment: Text.AlignLeft
                textFormat: Text.PlainText
                elide: Text.ElideRight
                text: row.app?.name ?? ""
            }

            Row {
                anchors.right: parent.right
                height: parent.height

                Cell {
                    text: row.app && RunningApps.measured ? (row.app.cpu * 100).toFixed(1) + "%" : ""
                    color: RunningApps.byMemory ? Theme.muted : Theme.text
                }

                Cell {
                    text: row.app ? root.formatMemory(row.app.memory) : ""
                    color: RunningApps.byMemory ? Theme.text : Theme.muted
                }
            }
        }
    }
}
