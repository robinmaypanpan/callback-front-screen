import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    readonly property bool timer: panel.alarmKind === "timer"
    color: "black"
    Rectangle { width: 128; height: 13; color: c.panel.beat ? c.panel.bright : c.panel.green }
    DotText { x: 4; y: 3; color: "black"; text: c.timer ? "Hourglass" : "Bell tower" }
    DotText { x: 4; y: 20; color: c.panel.green; text: c.timer ? "The last grain\nof sand falls." : "A great bell\nrings! It is:" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 47; color: c.panel.bright; dotW: 3; dotH: 4; text: c.panel.time }
    DotText { x: 4; y: 88; color: c.panel.green; text: c.panel.alarmTitle ? "A note reads:" : "" }
    DotText { x: 4; y: 100; color: c.panel.bright; text: c.panel.alarmTitle ? Dots.wrap(c.name, 15, 2) : "" }
    DotText { x: 4; y: 126; color: c.panel.green; text: (c.timer ? ["TICK", "TICK TOCK", "TICK TOCK TICK", ""] : ["DONG!", "  DONG!", "    DONG!", ""])[Math.floor(c.panel.pulse / 2) % 4] }
    DotText { id: typed; x: 4; y: 147; color: c.panel.typed; text: ">" + (c.timer ? "TURN GLASS" : c.panel.alarmKind === "event" ? "GO THERE" : "WAKE UP").slice(0, Math.max(0, c.panel.pulse % 24 - 3)) }
    Rectangle { x: 6 + typed.width; y: 147; width: 8; height: 8; color: c.panel.typed; visible: c.panel.cursorOn }
}
