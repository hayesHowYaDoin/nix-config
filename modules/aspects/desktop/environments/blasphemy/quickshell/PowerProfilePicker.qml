import Quickshell.Services.UPower
import QtQuick

// Power modes from power-profiles-daemon, side by side with the current one lit
Rectangle {
    id: root

    readonly property var profiles: {
        const all = [
            { icon: "\u{f032a}", label: "Saver", profile: PowerProfile.PowerSaver },
            { icon: "\u{f05d1}", label: "Balanced", profile: PowerProfile.Balanced }
        ];
        // Not every machine has this one
        if (PowerProfiles.hasPerformanceProfile) all.push({ icon: "\u{f14de}", label: "Performance", profile: PowerProfile.Performance });
        return all;
    }
    readonly property int selected: profiles.findIndex(entry => entry.profile === PowerProfiles.profile)
    readonly property real segmentWidth: (width - 8) / profiles.length

    implicitWidth: 376
    implicitHeight: 44
    radius: 14
    color: Theme.surface

    // Slides to whichever mode is current
    Rectangle {
        visible: root.selected >= 0
        x: 4 + root.selected * root.segmentWidth
        y: 4
        width: root.segmentWidth
        height: parent.height - 8
        radius: 10
        color: Theme.accent

        Behavior on x {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuint }
        }
    }

    Row {
        x: 4
        y: 4

        Repeater {
            model: root.profiles

            MouseArea {
                id: segment

                required property var modelData
                required property int index
                readonly property bool current: root.selected === index

                width: root.segmentWidth
                height: root.height - 8
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: PowerProfiles.profile = modelData.profile

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: Qt.alpha(Theme.text, 0.06)
                    visible: segment.containsMouse && !segment.current
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.icon
                        color: segment.current ? Theme.background : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 16
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.label
                        color: segment.current ? Theme.background : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: segment.current
                    }
                }
            }
        }
    }
}
