import QtQuick

// Shown briefly when a new track starts
IslandView {
    implicitWidth: 300
    implicitHeight: 56

    Artwork {
        id: artwork

        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        source: Media.current?.trackArtUrl ?? ""
    }

    TrackLabel {
        anchors {
            left: artwork.right
            right: equalizer.left
            margins: 12
            verticalCenter: parent.verticalCenter
        }
        player: Media.current
    }

    Equalizer {
        id: equalizer

        anchors {
            right: parent.right
            rightMargin: 18
            verticalCenter: parent.verticalCenter
        }
    }
}
