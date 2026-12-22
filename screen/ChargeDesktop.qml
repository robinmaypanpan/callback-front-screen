import QtQuick 2.6
Item {
    id: c
    property var panel
    readonly property int pc: panel.battery
    Checks { anchors.fill: parent }
    Rectangle { width: 128; height: 12; color: "white" }
    Rectangle { y: 12; width: 128; height: 1; color: "black" }
    DotText { x: 4; y: 2; color: "black"; text: c.panel.date }
    DotText { x: 125 - width; y: 2; color: "black"; text: c.pc + "%" }
    DeskWindow { x: 1; y: 18; width: 123; height: 58; title: "Clock"; DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 8; color: c.panel.ink; dotW: 2; dotH: 3; text: c.panel.time } }
    DeskWindow { x: 1; y: 84; width: 123; height: 70; title: c.panel.low ? "Battery" : "Charging"
        DotText { x: 6; y: 8; color: "black"; text: c.panel.low ? "Battery low!" : c.pc < 100 ? "Copying" + "...".slice(0, Math.floor(c.panel.pulse / 2) % 4) : "Finished" }
        Rectangle { x: 6; y: 23; width: 110; height: 12; color: "white"; border.color: "black"
            Item { x: 2; y: 2; width: 106 * c.pc / 100; height: 8; clip: true; Rectangle { anchors.fill: parent; color: c.panel.ink }
                Repeater { model: c.pc < 100 && !c.panel.low ? 15 : 0; Rectangle { x: index * 8 - 8 + c.panel.pulse * 2 % 8; width: 2; height: 8; color: "white" } } } }
        DotText { x: 6; y: 42; color: "black"; text: c.pc + (c.panel.low ? "% is left" : " of 100") } }
}
