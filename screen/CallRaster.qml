import QtQuick 2.6

// The bars weave up and down, each a little behind the last, and pass behind
// the caller's name.
Rectangle {
    id: c
    property var panel
    property int step: 3
    color: "black"
    Timer { interval: 80; repeat: true; running: c.panel.callMoves; onTriggered: ++c.step }
    Repeater {
        model: 5
        Column {
            id: bar
            readonly property color hue: c.panel.stripes[index]
            z: 1 + Math.cos(c.step / 9 + index * 1.2566) // below 0 it would be behind the black
            y: Math.round(70 + 66 * Math.sin(c.step / 9 + index * 1.2566))
            Repeater {
                model: 19
                Rectangle {
                    readonly property real f: Math.pow(1 - Math.abs(index - 9) / 10, 2)
                    readonly property real glow: index === 9 ? 0.45 : 0
                    width: 128; height: 1
                    color: Qt.rgba(bar.hue.r * f + (1 - bar.hue.r) * glow, bar.hue.g * f + (1 - bar.hue.g) * glow, bar.hue.b * f + (1 - bar.hue.b) * glow, 1)
                }
            }
        }
    }
    Rectangle { z: 3; y: 40; width: 128; height: 80; color: "black"
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 6; color: "#d8d8d8"; text: "INCOMING CALL" }
        CallName { anchors.horizontalCenter: parent.horizontalCenter; y: 41 - height / 2; ramp: c.panel.metal; who: c.panel.caller.toUpperCase() }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 67; color: "#f5c000"; text: c.panel.callerNumber.slice(-15) }
    }
}
