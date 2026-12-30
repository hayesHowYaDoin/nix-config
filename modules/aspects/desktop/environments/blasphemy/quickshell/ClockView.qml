import QtQuick

IslandView {
    implicitWidth: label.implicitWidth + 32
    implicitHeight: 32

    Text {
        id: label

        anchors.centerIn: parent
        text: Time.brief
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: true
    }
}
