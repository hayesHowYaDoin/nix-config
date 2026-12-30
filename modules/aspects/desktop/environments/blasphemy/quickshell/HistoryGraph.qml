import QtQuick
import QtQuick.Shapes

// A filled line of recent values, with the newest on the right
Item {
    id: root

    // Fractions from 0 to 1, oldest first
    property var values: []
    property int samples: 60
    property color color: Theme.accent

    readonly property var line: {
        if (!visible) return [];
        const step = width / (samples - 1);
        const start = width - (values.length - 1) * step;
        return values.map((value, index) =>
            Qt.point(start + index * step, 1 + (height - 2) * (1 - Math.max(0, Math.min(1, value)))));
    }

    Shape {
        anchors.fill: parent
        visible: root.line.length > 1
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.alpha(root.color, 0.15)

            PathPolyline {
                path: root.line.length > 1
                    ? [Qt.point(root.line[0].x, root.height), ...root.line, Qt.point(root.width, root.height)]
                    : []
            }
        }

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.5
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin

            PathPolyline {
                path: root.line
            }
        }
    }
}
