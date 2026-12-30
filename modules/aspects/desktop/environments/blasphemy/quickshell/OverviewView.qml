import QtQuick

IslandView {
    id: root

    signal clockClicked
    signal controlsClicked
    signal mediaClicked

    // Both sides get the width of the wider one, which keeps the clock centered
    readonly property real sideWidth: Math.max(workspaces.implicitWidth, status.implicitWidth)

    implicitWidth: clock.implicitWidth + (sideWidth + 32) * 2
    implicitHeight: header.height + (media.visible ? media.height + 10 : 0)

    Item {
        id: header

        width: parent.width
        height: 64

        Workspaces {
            id: workspaces

            anchors {
                left: parent.left
                leftMargin: 12
                verticalCenter: parent.verticalCenter
            }
            height: 32
        }

        MouseArea {
            anchors.centerIn: parent
            width: clock.implicitWidth
            height: clock.implicitHeight
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clockClicked()

            Column {
                id: clock

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Time.brief
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 20
                    font.bold: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Time.full
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            }
        }

        Row {
            id: status

            anchors {
                right: parent.right
                rightMargin: 12
                verticalCenter: parent.verticalCenter
            }

            BarButton {
                text: Wifi.icon
                textColor: Wifi.network ? Theme.text : Theme.muted
                onClicked: root.controlsClicked()
            }
            BarButton {
                text: BluetoothRadio.icon
                textColor: BluetoothRadio.enabled ? Theme.text : Theme.muted
                onClicked: root.controlsClicked()
            }
            Volume {}
            Battery {}
        }
    }

    MouseArea {
        id: media

        anchors {
            top: header.bottom
            left: parent.left
            right: parent.right
            leftMargin: 10
            rightMargin: 10
        }
        height: 48
        visible: Media.current !== null
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.mediaClicked()

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: Qt.alpha(Theme.text, media.containsMouse ? 0.08 : 0)
        }

        Artwork {
            id: artwork

            x: 6
            anchors.verticalCenter: parent.verticalCenter
            source: Media.current?.trackArtUrl ?? ""
        }

        TrackLabel {
            anchors {
                left: artwork.right
                right: playButton.left
                margins: 10
                verticalCenter: parent.verticalCenter
            }
            player: Media.current
        }

        PlayButton {
            id: playButton

            anchors {
                right: parent.right
                rightMargin: 6
                verticalCenter: parent.verticalCenter
            }
            player: Media.current
            fontSize: 20
        }
    }
}
