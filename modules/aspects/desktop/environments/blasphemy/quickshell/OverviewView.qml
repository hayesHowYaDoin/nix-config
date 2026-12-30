import QtQuick

IslandView {
    id: root

    signal clockClicked
    signal controlsClicked

    // Both sides get the width of the wider one, which keeps the clock centered
    readonly property real sideWidth: Math.max(workspaces.implicitWidth, status.implicitWidth)

    implicitWidth: clock.implicitWidth + (sideWidth + 32) * 2
    implicitHeight: 64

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
