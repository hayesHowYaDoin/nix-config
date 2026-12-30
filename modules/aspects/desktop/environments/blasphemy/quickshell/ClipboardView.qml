import Quickshell
import QtQuick

IslandView {
    id: root

    // Sent just before something is copied again
    signal chosen

    readonly property int rowHeight: 40
    property int selected: 0
    // Where the pointer last was, or null when the view has just opened
    property var pointer: null

    function choose() {
        if (selected >= results.values.length) return;
        const entry = results.values[selected];
        chosen();
        Clipboard.copy(entry);
    }

    function remove() {
        if (selected >= results.values.length) return;
        Clipboard.remove(results.values[selected]);
        selected = Math.max(0, Math.min(selected, results.values.length - 1));
    }

    // Rows also move under a resting pointer, which shouldn't select anything
    function pointAt(index: int, position: point) {
        const moved = pointer !== null && (pointer.x !== position.x || pointer.y !== position.y);
        pointer = position;
        if (moved) selected = index;
    }

    function move(step: int) {
        if (list.count > 0) selected = (selected + step + list.count) % list.count;
    }

    onSelectedChanged: list.positionViewAtIndex(selected, ListView.Contain)

    focusItem: searchField
    onCurrentChanged: {
        if (!current) return;
        Clipboard.refresh();
        searchField.text = "";
        selected = 0;
        pointer = null;
    }

    implicitWidth: 420
    implicitHeight: searchField.height + 24 + Math.max(1, Math.min(list.count, 8)) * rowHeight

    SearchField {
        id: searchField

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 8
        }
        placeholder: "Search clipboard"
        onTextChanged: root.selected = 0
        onMoved: step => root.move(step)
        onAccepted: root.choose()
        onDeleted: root.remove()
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
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        currentIndex: -1

        model: ScriptModel {
            id: results

            objectProp: "id"
            values: Clipboard.search(searchField.text)
        }

        delegate: ClipboardRow {
            required property var modelData
            required property int index

            entry: modelData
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

    Text {
        anchors.centerIn: list
        visible: list.count === 0
        text: Clipboard.entries.length === 0 ? "Nothing copied yet" : "No matches"
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
