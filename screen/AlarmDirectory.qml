import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    readonly property var files: panel.alarmKind === "timer" ? ["TIME IS UP", "GO AND LOOK", "HURRY"] : panel.alarmKind === "event" ? ["GET READY", "SHOES", "GO"] : ["GET UP", "COFFEE", "GO"]
    color: panel.screenBlue
    DotText { x: 4; y: 4; color: c.panel.lightBlue; text: "LOAD\"$\",8" }
    DotText { x: 4; y: 17; color: c.panel.lightBlue; text: "0" }
    Rectangle { x: 20; y: 16; width: 108; height: 10; color: c.panel.beat ? "#f5c000" : c.panel.lightBlue }
    DotText { x: 22; y: 17; color: c.panel.screenBlue; text: "\"" + c.name.slice(0, 10).toUpperCase() + "\"" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 37; color: "white"; dotW: 3; dotH: 4; text: c.panel.time }
    // The highlight walks down the files.
    Repeater { model: c.files
        Item { y: 82 + index * 13; width: 128; height: 11
            readonly property bool on: Math.floor(c.panel.pulse / 3) % 3 === index
            Rectangle { x: 2; width: 124; height: 11; color: "#f5c000"; visible: parent.on }
            DotText { x: 4; y: 2; color: parent.on ? c.panel.screenBlue : c.panel.lightBlue; text: (index + 1) + " \"" + modelData + "\"" } } }
    DotText { x: 4; y: 126; color: c.panel.lightBlue; text: "0 BLOCKS FREE." }
    DotText { x: 4; y: 137; color: c.panel.lightBlue; text: "READY." }
    Rectangle { x: 4; y: 148; width: 8; height: 8; color: c.panel.lightBlue; visible: c.panel.cursorOn }
}
