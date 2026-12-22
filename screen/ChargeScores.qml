import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: "black"
    DotText { x: 4; y: 5; color: c.panel.stripes[0]; text: "1UP" }
    DotText { x: 4; y: 15; color: "white"; text: c.pc }
    DotText { x: 125 - width; y: 5; color: c.panel.stripes[0]; text: "HI-SCORE" }
    DotText { x: 125 - width; y: 15; color: "white"; text: "100" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 38; color: "white"; dotW: 3; dotH: 4; text: c.panel.time }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 84; color: c.panel.stripes[c.panel.low ? 0 : c.pc < 100 ? 2 + Math.floor(c.panel.pulse / 4) % 3 : 3]; text: c.panel.low ? "LOW ENERGY!" : c.pc < 100 ? "POWER UP!" : "FULL POWER!" }
    Repeater { model: 10; Rectangle { x: 6 + index * 12; y: 98 + 18 - height; width: 9; height: 6 + index * 1.4; 
        readonly property color hue: c.panel.stripes[index < 3 ? 0 : index < 6 ? 2 : 3]
        color: index < c.panel.level(10) ? hue : index < c.panel.sweep(10) ? Qt.darker(hue, 5) : "#08080f" } }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 130; color: c.panel.stripes[2]; text: "ENERGY " + c.pc + "%" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 147; color: "#909090"; text: c.panel.low ? "INSERT CHARGER" : "CREDIT 00" }
}
