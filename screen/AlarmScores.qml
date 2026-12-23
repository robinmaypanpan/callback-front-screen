import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    color: "black"
    DotText { x: 4; y: 5; color: c.panel.stripes[0]; text: "1UP" }
    DotText { x: 125 - width; y: 5; color: c.panel.stripes[0]; text: c.panel.alarmWord.toUpperCase() }
    Bell { anchors.horizontalCenter: parent.horizontalCenter; y: 18; panel: c.panel }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 73; color: "white"; dotW: 2; dotH: 3; text: c.panel.time }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 101; color: c.panel.stripes[Math.floor(c.panel.pulse / 3) % 5]; dotW: 2; dotH: 2; text: c.panel.alarmKind === "timer" ? "TIME UP" : "START!" }
    // A row of lights runs round and round.
    Repeater { model: 10; Rectangle { x: 6 + index * 12; y: 123; width: 9; height: 7; color: (index + c.panel.pulse) % 5 < 2 ? c.panel.stripes[2] : "#282010" } }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 141; color: c.panel.alarmTitle ? "white" : c.panel.stripes[3]; text: c.panel.alarmTitle ? c.name.slice(0, 15).toUpperCase() : "PLAYER 1 READY" }
}
