import QtQuick

// Decorative: the bars don't follow the actual sound
Row {
    id: root

    property int step: 0

    height: 12
    spacing: 2

    // Stepping a few times a second takes far less power than a smooth animation
    Timer {
        interval: 120
        repeat: true
        running: root.visible
        onTriggered: root.step++
    }

    Repeater {
        model: [0.9, 1.3, 0.7]

        Rectangle {
            required property real modelData
            required property int index

            anchors.bottom: parent.bottom
            width: 3
            radius: 1
            height: 3 + (root.height - 3) * Math.abs(Math.sin(root.step * modelData * 0.6 + index * 2))
            color: Theme.accent
        }
    }
}
