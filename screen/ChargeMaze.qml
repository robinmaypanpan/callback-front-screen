import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: panel.screenBlue
    Maze { anchors.fill: parent; color: "#1c1a60" }
    Item { y: 160 * (1 - c.pc / 100); width: 128; height: 160 - y; clip: true; Maze { y: -parent.y; width: 128; height: 160; color: "#f5c000" } }
    // A glow climbs through the charged part.
    Item {
        readonly property int upTo: 160 * (1 - c.pc / 100)
        visible: c.pc < 100 && !c.panel.low
        y: 160 - (c.panel.pulse * 6) % (160 - upTo + 24); width: 128; height: 12; clip: true
        opacity: y < upTo ? 0 : 1
        Maze { y: -parent.y; width: 128; height: 160; color: "white" }
    }
    Rectangle { x: 16; y: 40; width: 96; height: 80; color: c.panel.screenBlue }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 47; color: "white"; dotW: 2; dotH: 3; text: c.panel.time }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 80; color: "#f5c000"; dotW: 2; dotH: 2; text: c.pc + "%" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 105; color: c.panel.low ? "white" : c.panel.lightBlue; text: c.panel.low ? "LOW BATTERY" : c.pc < 100 ? "CHARGING" : "CHARGED" }
}
