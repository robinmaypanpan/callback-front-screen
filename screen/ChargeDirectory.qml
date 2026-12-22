import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: panel.screenBlue
    DotText { x: 4; y: 4; color: c.panel.lightBlue; text: "LOAD\"$\",8" }
    DotText { x: 4; y: 17; color: c.panel.lightBlue; text: "0" }
    Rectangle { x: 20; y: 16; width: 108; height: 10; color: c.panel.lightBlue }
    DotText { x: 22; y: 17; color: c.panel.screenBlue; text: c.panel.low ? "\"LOW POWER\"" : c.pc < 100 ? "\"CHARGING\"" : "\"CHARGED\"" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 37; color: "white"; dotW: 3; dotH: 4; text: c.panel.time }
    DotText { x: 4; y: 80; color: "#f5c000"; text: c.pc + "  \"POWER\"" }
    DotText { x: 4; y: 92; color: c.panel.lightBlue; text: (100 - c.pc) + " BLOCKS FREE." }
    Repeater { model: 24; Rectangle { x: 4 + index % 12 * 10; y: 108 + Math.floor(index / 12) * 10; width: 8; height: 8; color: index < c.panel.level(24) ? "#f5c000" : index < c.panel.sweep(24) ? c.panel.lightBlue : "#201c58" } }
    DotText { x: 4; y: 136; color: c.panel.lightBlue; text: "READY." }
    Rectangle { x: 4; y: 147; width: 8; height: 8; color: c.panel.lightBlue; visible: c.panel.cursorOn }
}
