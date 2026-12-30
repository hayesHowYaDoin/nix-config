import QtQuick

BarButton {
    property var player: null

    text: player?.isPlaying ? "\u{f03e4}" : "\u{f040a}"
    enabled: player?.canTogglePlaying ?? false
    opacity: enabled ? 1 : 0.3
    onClicked: player.togglePlaying()
}
