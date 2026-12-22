import QtQuick 2.6

// Shaded color bars, brightest in the middle, as in C64 demos.
Column {
    id: bars
    property var colors
    property int shift
    property bool flip
    property int half: 4          // rows on each side of a bar's middle
    Repeater {
        model: 5
        Column {
            readonly property color c: bars.colors[((bars.flip ? 4 - index : index) + bars.shift) % 5]
            Repeater {
                model: bars.half * 2 + 1
                Rectangle {
                    // Squared, since the panel shows dark shades brighter than they are.
                    readonly property real f: Math.pow(1 - Math.abs(index - bars.half) / (bars.half + 1), 2)
                    readonly property real glow: index === bars.half ? 0.45 : 0
                    width: bars.width; height: 1
                    color: Qt.rgba(c.r * f + (1 - c.r) * glow, c.g * f + (1 - c.g) * glow, c.b * f + (1 - c.b) * glow, 1)
                }
            }
        }
    }
}
