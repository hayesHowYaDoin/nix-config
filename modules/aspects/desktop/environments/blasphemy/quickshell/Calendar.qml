import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

WipePopup {
    id: root

    panelWidth: 300
    panelHeight: 300

    function showMonth(year, month) {
        const first = new Date(year, month, 1)
        grid.year = first.getFullYear()
        grid.month = first.getMonth()
    }

    onVisibleChanged: {
        const now = new Date();
        if (visible) showMonth(now.getFullYear(), now.getMonth());
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12

        RowLayout {
            BarButton {
                text: "<"
                onClicked: root.showMonth(grid.year, grid.month - 1)
            }

            Text {
                text: grid.title
                color: Theme.accent
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
            }

            BarButton {
                text: ">"
                onClicked: root.showMonth(grid.year, grid.month + 1)
            }
        }

        DayOfWeekRow {
            Layout.fillWidth: true
            delegate: Text {
                required property string shortName

                text: shortName
                color: Theme.muted
                horizontalAlignment: Text.AlignHCenter
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }

        MonthGrid {
            id: grid

            Layout.fillWidth: true
            Layout.fillHeight: true
            delegate: Text {
                required property var model

                text: model.day
                color: model.today ? Theme.accent : Theme.text
                opacity: model.month === grid.month ? 1 : 0.3
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
