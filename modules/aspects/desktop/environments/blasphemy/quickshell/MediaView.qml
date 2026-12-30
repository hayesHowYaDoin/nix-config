import QtQuick

IslandView {
    id: root

    readonly property var player: Media.current
    readonly property bool timed: (player?.positionSupported && player?.lengthSupported && player?.length > 0) ?? false

    function formatTime(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor(total / 60) % 60;
        const rest = String(total % 60).padStart(2, "0");
        return hours > 0 ? hours + ":" + String(minutes).padStart(2, "0") + ":" + rest : minutes + ":" + rest;
    }

    implicitWidth: 360
    implicitHeight: content.implicitHeight + 32

    // Players don't announce their position, it has to be asked for
    Timer {
        interval: 500
        repeat: true
        triggeredOnStart: true
        running: root.current && (root.player?.isPlaying ?? false)
        onTriggered: root.player?.positionChanged()
    }

    Column {
        id: content

        anchors.centerIn: parent
        width: parent.width - 32
        spacing: 10

        Row {
            width: parent.width
            spacing: 14

            Artwork {
                id: artwork

                width: 96
                height: 96
                radius: 14
                source: root.player?.trackArtUrl ?? ""
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - artwork.width - parent.spacing
                spacing: 4

                TrackLabel {
                    width: parent.width
                    player: root.player
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root.player?.trackAlbum ?? ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }
        }

        Column {
            width: parent.width
            // Live streams have no length to show
            visible: root.timed

            SeekBar {
                id: seekBar

                width: parent.width
                enabled: root.player?.canSeek ?? false
                progress: root.timed ? root.player.position / root.player.length : 0
                onMoved: progress => root.player.position = progress * root.player.length
            }

            Item {
                width: parent.width
                height: elapsed.implicitHeight

                Text {
                    id: elapsed

                    text: root.timed ? root.formatTime(seekBar.shown * root.player.length) : ""
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    anchors.right: parent.right
                    text: root.timed ? root.formatTime(root.player.length) : ""
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            BarButton {
                text: "\u{f04ae}"
                fontSize: 22
                enabled: root.player?.canGoPrevious ?? false
                opacity: enabled ? 1 : 0.3
                onClicked: root.player.previous()
            }

            PlayButton {
                player: root.player
                fontSize: 22
            }

            BarButton {
                text: "\u{f04ad}"
                fontSize: 22
                enabled: root.player?.canGoNext ?? false
                opacity: enabled ? 1 : 0.3
                onClicked: root.player.next()
            }
        }

        // Picks between players when several are open
        Flow {
            width: parent.width
            visible: Media.players.length > 1

            Repeater {
                model: Media.players

                BarButton {
                    required property var modelData

                    text: modelData?.identity ?? ""
                    textColor: modelData === root.player ? Theme.accent : Theme.muted
                    onClicked: Media.preferred = modelData
                }
            }
        }
    }
}
