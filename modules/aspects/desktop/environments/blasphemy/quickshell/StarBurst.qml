import QtQuick
import QtQuick.Particles

// Scatters text glyphs from across its own area each time burst() is called
Item {
    id: root

    property var glyphs: ["*", "+", "~"]
    property int count: 75
    property int duration: 700
    property int starSize: 12
    property real speed: 60
    property real gravity: 200
    // Repeating a color makes it more common
    property list<color> colors: [
        Theme.text,
        Theme.accent,
        "#" + Theme.palette.base07, // lavender
        "#" + Theme.palette.base06 // cream
    ]

    // 0 is all Theme.text, 1 is the full color
    property real colorStrength: 0.6

    // Particles redraw every frame, so only run while they're needed
    readonly property bool running: lifetime.running

    // Stopping early leaves particles frozen in place, so hide them
    visible: running

    function burst() {
        lifetime.restart();
        emitter.burst(count);
    }

    Timer {
        id: lifetime
        interval: root.duration * 1.4
    }

    ParticleSystem {
        id: particles
        running: root.running
    }

    ItemParticle {
        system: particles
        fade: true

        delegate: Text {
            text: root.glyphs[Math.floor(Math.random() * root.glyphs.length)]
            color: {
                const pick = root.colors[Math.floor(Math.random() * root.colors.length)];
                return Qt.tint(Theme.text, Qt.alpha(pick, root.colorStrength));
            }
            font.family: Theme.fontFamily
            font.pixelSize: root.starSize * (0.8 + Math.random())
            font.bold: true
            rotation: Math.random() * 60 - 30

            NumberAnimation on scale {
                from: 0
                to: 1
                duration: 150
                easing.type: Easing.OutBack
            }
        }
    }

    Emitter {
        id: emitter

        system: particles
        anchors.fill: parent
        enabled: false
        lifeSpan: root.duration
        lifeSpanVariation: root.duration * 0.4
        velocity: AngleDirection {
            angleVariation: 180
            magnitude: root.speed
            magnitudeVariation: root.speed * 0.7
        }
        acceleration: PointDirection { y: root.gravity }
    }
}
