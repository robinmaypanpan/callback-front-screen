import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    color: panel.screenBlue
    Maze { anchors.fill: parent; color: "#1c1a60" }
    // Light spreads up and down through the maze from the bell.
    Repeater { model: 6
        Item {
            id: ring
            readonly property int far: (Math.floor(index / 2) * 27 + c.panel.pulse * 5) % 81
            y: index % 2 ? 80 + far : 72 - far; width: 128; height: 8; clip: true
            Maze { y: -ring.y; width: 128; height: 160; color: "#f5c000" }
        } }
    Rectangle { x: 16; y: 16; width: 96; height: 128; color: c.panel.screenBlue }
    Bell { anchors.horizontalCenter: parent.horizontalCenter; y: 23; panel: c.panel }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 81; color: "white"; dotW: 2; dotH: 3; text: c.panel.time }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 115; color: "#f5c000"; text: Dots.wrap(c.name.toUpperCase(), 11, 2) }
}
