import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: panel.screenBlue
    Rectangle { width: 128; height: 14; color: c.panel.lightBlue }
    DotText { x: 4; y: 3; color: c.panel.screenBlue; text: c.panel.date }
    DotText { x: 125 - width; y: 3; color: c.panel.screenBlue; text: c.panel.ampm }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 23; color: c.panel.ink; dotW: 2; dotH: 3; text: c.panel.time }
    Rectangle { x: 12; y: 60; width: 98; height: 42; color: c.panel.lightBlue }
    Rectangle { x: 110; y: 73; width: 6; height: 16; color: c.panel.lightBlue }
    Rectangle { x: 15; y: 63; width: 92; height: 36; color: c.panel.screenBlue }
    Repeater { model: 10; Rectangle { x: 17 + index * 9; y: 65; width: 7; height: 32; visible: index < c.panel.sweep(10); color: index < c.panel.level(10) ? c.panel.ink : c.panel.lightBlue } }
    DotText { x: 4; y: 113; color: c.panel.accent; text: (c.panel.low ? "BATTERY LOW " : c.pc < 100 ? "CHARGING " : "CHARGED ") + c.pc + "%" }
    DotText { x: 4; y: 130; color: c.panel.lightBlue; text: "READY." }
    Rectangle { x: 4; y: 141; width: 8; height: 8; color: c.panel.lightBlue; visible: c.panel.cursorOn }
}
