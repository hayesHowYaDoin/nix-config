import Quickshell
import QtQuick

IslandView {
    id: root

    // Sent just before an app starts, or an answer is copied
    signal chosen

    readonly property string answer: Calculator.evaluate(input.text)
    readonly property int rowHeight: 40
    readonly property string matches: results.values.map(app => app.id).join("\n")
    property string settledMatches
    property int selected: 0
    // Where the pointer last was, or null when the view has just opened
    property var pointer: null

    function choose() {
        if (answer !== "") {
            chosen();
            Quickshell.execDetached(["wl-copy", "--", answer]);
        } else if (selected < results.values.length) {
            const app = results.values[selected];
            chosen();
            Apps.launch(app);
        }
    }

    // Rows also move under a resting pointer, which shouldn't select anything
    function pointAt(index: int, position: point) {
        const moved = pointer !== null && (pointer.x !== position.x || pointer.y !== position.y);
        pointer = position;
        if (moved) selected = index;
    }

    function settle() {
        if (matches === settledMatches) return;
        settledMatches = matches;
        selected = 0;
    }

    function move(step: int) {
        if (list.count > 0) selected = (selected + step + list.count) % list.count;
    }

    // Quickshell looks for new apps whenever a nearby folder changes, and an app
    // can drop out for an instant while it does. Waiting for things to settle
    // keeps that from moving the selection.
    onMatchesChanged: Qt.callLater(settle)
    onSelectedChanged: list.positionViewAtIndex(selected, ListView.Contain)

    focusItem: input
    onCurrentChanged: {
        if (!current) return;
        input.text = "";
        selected = 0;
        pointer = null;
    }

    implicitWidth: 420
    implicitHeight: searchField.height + 24 + (list.visible ? Math.min(list.count, 8) * rowHeight : rowHeight)

    Item {
        id: searchField

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 8
        }
        height: 36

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
                if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) root.move(1);
                else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) root.move(-1);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (!event.isAutoRepeat) root.choose();
                } else return;
                event.accepted = true;
            }

            Text {
                visible: input.text === ""
                text: "Search apps, or type a sum"
                color: Theme.muted
                font: input.font
            }
        }
    }

    ListView {
        id: list

        anchors {
            top: searchField.bottom
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 8
        }
        visible: root.answer === "" && count > 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        currentIndex: -1

        model: ScriptModel {
            id: results

            // Kept up to date while closed too, so that it opens instantly
            values: Apps.search(input.text)
        }

        delegate: LauncherRow {
            required property var modelData
            required property int index

            app: modelData
            width: ListView.view.width
            height: root.rowHeight
            selected: index === root.selected
            onPositionChanged: mouse => root.pointAt(index, mapToItem(null, mouse.x, mouse.y))
            onClicked: {
                root.selected = index;
                root.choose();
            }
        }
    }

    // The answer to a sum, or why there's nothing to show
    Text {
        anchors {
            top: searchField.bottom
            left: parent.left
            right: parent.right
            leftMargin: 20
            rightMargin: 20
            topMargin: 8
        }
        height: root.rowHeight
        visible: !list.visible
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: root.answer !== "" ? "= " + root.answer : "No matches"
        color: root.answer !== "" ? Theme.accent : Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: root.answer !== "" ? 18 : Theme.fontSize
        font.bold: root.answer !== ""
    }

    Text {
        anchors {
            right: parent.right
            rightMargin: 20
            top: searchField.bottom
            topMargin: 8
        }
        height: root.rowHeight
        visible: root.answer !== ""
        verticalAlignment: Text.AlignVCenter
        text: "Enter to copy"
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
    }
}
