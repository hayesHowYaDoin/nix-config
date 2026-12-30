import QtQuick

IslandView {
    implicitWidth: 260
    implicitHeight: 40

    Text {
        id: icon

        anchors {
            left: parent.left
            leftMargin: 16
            verticalCenter: parent.verticalCenter
        }
        text: LevelMonitor.icon
        color: LevelMonitor.dimmed ? Theme.muted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: 18
    }

    Rectangle {
        id: track

        anchors {
            left: icon.right
            right: percentage.left
            leftMargin: 12
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        height: 6
        radius: 3
        color: Theme.surface

        Rectangle {
            width: parent.width * LevelMonitor.level
            height: parent.height
            radius: parent.radius
            color: LevelMonitor.dimmed ? Theme.muted : Theme.accent

            Behavior on width {
                NumberAnimation { duration: 100 }
            }
        }
    }

    Text {
        id: percentage

        anchors {
            right: parent.right
            rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        // Wide enough for "100%", so the bar doesn't shift as digits change
        width: 32
        horizontalAlignment: Text.AlignRight
        text: Math.round(LevelMonitor.level * 100) + "%"
        color: LevelMonitor.dimmed ? Theme.muted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
