import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: panel.lightBlue
    Rectangle { x: 6; y: 8; width: 116; height: 144; color: c.panel.screenBlue }
    DotText { x: 9; y: 13; color: c.panel.lightBlue; text: "LOAD\"POWER\",8" }
    DotText { x: 9; y: 30; color: c.panel.lightBlue; text: c.panel.low ? "?LOW POWER" : c.pc < 100 ? "LOADING" + "...".slice(0, Math.floor(c.panel.pulse / 2) % 4) : "READY." }
    DotText { x: 9; y: 40; color: "#f5c000"; text: c.pc + (c.panel.low ? "% LEFT" : "% CHARGED") }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 60; color: "white"; dotW: 2; dotH: 4; text: c.panel.time }
    Repeater { model: 10; Rectangle { x: 12 + index * 11; y: 108; width: 9; height: 14; color: index < c.panel.level(10) ? "#f5c000" : index < c.panel.sweep(10) ? c.panel.lightBlue : "#201c58" } }
    Rectangle { x: 9; y: 136; width: 8; height: 8; color: c.panel.lightBlue; visible: c.panel.cursorOn }
}
