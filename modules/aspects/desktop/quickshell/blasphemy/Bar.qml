import Quickshell
import QtQuick

PanelWindow {
    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 32
    color: Qt.alpha(Theme.background, 0.8)

    Workspaces {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
    }

    Clock {
        anchors.centerIn: parent
    }

    Row {
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }

        Volume {
            height: parent.height
        }

        Battery {
            height: parent.height
        }
    }
}
