import QtQuick

BarButton {
    id: root

    property bool isBrief: true
  
    text: isBrief ? Time.brief : Time.full
    onClicked: calendar.toggle()

    Calendar {
        id: calendar

        anchor.item: root
    }
}
