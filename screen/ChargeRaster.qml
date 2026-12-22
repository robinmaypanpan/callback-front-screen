import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: "black"
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 8; color: "white"; dotW: 2; dotH: 3; text: c.panel.time }
    Item { y: 40 + 116 * (1 - c.pc / 100); width: 128; height: 116 * c.pc / 100; clip: true
        Repeater { model: 4; RasterBars { y: parent.height - 45 * index - (c.panel.low ? 0 : c.panel.pulse * 3 % 45); width: 128; half: 4; colors: c.panel.stripes } } }
    Rectangle { x: 18; y: 82; width: 92; height: 42; color: "black" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 87; color: "#f5c000"; dotW: 2; dotH: 2; text: c.pc + "%" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 110; color: c.panel.low ? c.panel.stripes[0] : "#d8d8d8"; text: c.panel.low ? "LOW BATTERY" : c.pc < 100 ? "CHARGING" : "CHARGED" }
}
