import QtQuick

// The search box at the top of the launcher and the clipboard history
Item {
    id: root

    property alias text: input.text
    property alias placeholder: hint.text

    signal moved(int step)
    signal accepted
    // Delete was pressed with nothing after the cursor to remove
    signal deleted

    function forceActiveFocus() {
        input.forceActiveFocus();
    }

    implicitHeight: 36

    Text {
        id: searchIcon

        anchors {
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: "\u{f0349}"
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 18
    }

    TextInput {
        id: input

        anchors {
            left: searchIcon.right
            right: parent.right
            leftMargin: 14
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        clip: true
        color: Theme.text
        selectionColor: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: 15

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) root.moved(1);
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) root.moved(-1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (!event.isAutoRepeat) root.accepted();
            } else if (event.key === Qt.Key_Delete && selectedText === "" && cursorPosition === length) root.deleted();
            else return;
            event.accepted = true;
        }

        Text {
            id: hint

            visible: input.text === ""
            color: Theme.muted
            font: input.font
        }
    }
}
