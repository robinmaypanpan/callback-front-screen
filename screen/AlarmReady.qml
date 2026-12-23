import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    color: panel.beat ? "#f5c000" : panel.lightBlue
    Rectangle { x: 6; y: 8; width: 116; height: 144; color: c.panel.screenBlue }
    DotText { x: 9; y: 13; color: c.panel.lightBlue; text: "RUN" }
    DotText { x: 9; y: 27; color: "#f5c000"; text: c.panel.alarmKind === "timer" ? "?OUT OF TIME\n ERROR" : c.panel.alarmKind === "event" ? "?RUNNING LATE\n ERROR" : "?STILL ASLEEP\n ERROR" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 57; color: "white"; dotW: 2; dotH: 5; text: c.panel.time }
    DotText { x: 9; y: 108; color: "white"; text: Dots.wrap(c.name.toUpperCase(), 13, 2) }
    DotText { x: 9; y: 130; color: c.panel.lightBlue; text: "READY." }
    Rectangle { x: 9; y: 141; width: 8; height: 8; color: c.panel.lightBlue; visible: c.panel.cursorOn }
}
