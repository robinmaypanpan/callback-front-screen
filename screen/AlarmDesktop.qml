import QtQuick 2.6
import "dots.js" as Dots
Item {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    Checks { anchors.fill: parent }
    Rectangle { width: 128; height: 12; color: "white" }
    Rectangle { y: 12; width: 128; height: 1; color: "black" }
    DotText { x: 4; y: 2; color: "black"; text: c.panel.date }
    DeskWindow { x: 1; y: 17; width: 123; height: 138; title: c.panel.alarmWord
        Bell { anchors.horizontalCenter: parent.horizontalCenter; y: 7; panel: c.panel; ink: "black"; shine: "white" }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 62; color: c.panel.ink; dotW: 2; dotH: 3; text: c.panel.time }
        Rectangle { x: 6; y: 90; width: 110; height: 1; color: "black" }
        DotText { x: 6; y: 97; color: "black"; text: c.panel.alarmTitle ? Dots.wrap(c.name, 13, 2) : c.panel.alarmKind === "timer" ? "Time is up!" : "It is time!" } }
}
