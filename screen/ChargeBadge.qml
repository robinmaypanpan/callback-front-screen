import QtQuick 2.6
Rectangle {
    id: c
    property var panel
    readonly property int pc: panel.battery
    color: "black"
    Text { anchors.horizontalCenter: parent.horizontalCenter; y: 8; color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 22; text: c.panel.time }
    Repeater { model: 5
        Item { x: 14; y: 100 - index * 13; width: 100; height: 10
            Rectangle { anchors.fill: parent; color: "#08080f" }
            Rectangle { height: 10; width: Math.max(0, Math.min(1, c.panel.sweep(20) / 4 - index)) * 100; color: Qt.darker(c.panel.stripes[4 - index], 5) }
            Rectangle { height: 10; width: Math.max(0, Math.min(1, c.pc / 20 - index)) * 100; color: c.panel.stripes[4 - index] } } }
    Text { anchors.horizontalCenter: parent.horizontalCenter; y: 117; color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 20; text: c.pc + "%" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 146; color: c.panel.low ? c.panel.stripes[0] : "#ff6800"; text: c.panel.low ? "LOW BATTERY" : c.pc < 100 ? "CHARGING" : "CHARGED" }
}
