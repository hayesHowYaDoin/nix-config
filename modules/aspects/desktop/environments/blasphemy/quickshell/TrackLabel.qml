import QtQuick

Column {
    id: root

    property var player: null

    spacing: 1

    Text {
        width: parent.width
        text: root.player?.trackTitle ?? ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    Text {
        width: parent.width
        text: root.player?.trackArtist || root.player?.identity || ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
    }
}
