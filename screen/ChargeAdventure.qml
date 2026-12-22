import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: "black"
    Rectangle { width: 128; height: 13; color: c.panel.green }
    DotText { x: 4; y: 3; color: "black"; text: c.panel.low ? "Dark cave" : "Campfire" }
    DotText { x: 125 - width; y: 3; color: "black"; text: c.pc + "%" }
    DotText { x: 4; y: 19; color: c.panel.green; text: c.panel.low ? "It is getting\ndark. The clock\nreads:" : "You rest by the\nfire. The clock\nreads:" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 55; color: c.panel.bright; dotW: 2; dotH: 3; text: c.panel.time }
    DotText { x: 4; y: 90; color: c.panel.green; text: c.panel.low ? "Your lamp dims.\n" + c.pc + "% is left." : "Your lamp is\n" + (c.pc < 100 ? c.pc + "% full." : "full.") }
    Rectangle { x: 4; y: 117; width: 120; height: 8; color: "transparent"; border.color: c.panel.green }
    Rectangle { x: 6; y: 119; width: 116 * c.panel.sweep(20) / 20; height: 4; color: Qt.darker(c.panel.green, 4) }
    Rectangle { x: 6; y: 119; width: 116 * c.pc / 100; height: 4; color: c.panel.bright }
    DotText { x: 4; y: 147; color: c.panel.typed; id: typed; text: c.panel.low ? ">FIND CHARGER" : ">" + "WAIT".slice(0, c.pc < 100 ? Math.max(0, c.panel.pulse % 24 - 3) : 4) }
    Rectangle { x: 6 + typed.width; y: 147; width: 8; height: 8; color: c.panel.typed; visible: c.panel.cursorOn }
}
