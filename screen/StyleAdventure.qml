import QtQuick 2.6
import "dots.js" as Dots
import "rooms.js" as Rooms

// A text adventure: the room changes through the day, a message is a note.
Panel {
    id: p
    alarmScreen: Component { AlarmAdventure { panel: p } }
    callScreen: Component { CallAdventure { panel: p } }
    chargeScreen: Component { ChargeAdventure { panel: p } }
    playScreen: Component { PlayAdventure { panel: p } }
    color: "black"
    readonly property color green: "#30c000"
    readonly property color bright: "#a0ff0c"
    readonly property color typed: "#f5c000"
    readonly property var room: Rooms.room(hour)
    Rectangle { width: 128; height: 13; color: p.green }
    DotText { x: 4; y: 3; color: "black"; text: p.room.name }
    DotText { x: 125 - width; y: 3; color: "black"; text: p.battery + "%" }
    Item {
        visible: !p.hasText
        anchors.fill: parent
        DotText { x: 4; y: 19; color: p.green; lineGap: 3; text: Dots.wrap(p.room.text + " A clock here reads:", 15, 4) }
        DotText { id: now; anchors.horizontalCenter: parent.horizontalCenter; y: 69; color: p.bright; dotW: 3; dotH: 4; text: p.time }
        DotText { anchors.right: now.right; anchors.rightMargin: 3; y: 101; color: p.bright; text: p.ampm }
        DotText { x: 4; y: 120; color: p.green; text: "It is " + p.date.slice(4) + "." }
        DotText { visible: p.alarmSet; x: 4; y: 131; color: p.bright; text: "An alarm is set" }
    }
    Item {
        visible: p.hasText
        DotText { id: scene; x: 4; y: 17; color: p.green; text: Dots.wrap("It is " + p.time + (p.ampm ? " " + p.ampm : "") + ". A note from " + Dots.plain(p.sender).slice(0, 15).toUpperCase() + " is here.", 15, 4) }
        DotText { id: read; x: 4; anchors.top: scene.bottom; anchors.topMargin: 5; color: p.typed; text: ">READ NOTE" }
        DotText { visible: p.texts > 1; x: 125 - width; anchors.top: read.top; color: p.green; text: "+" + (p.texts - 1) }
        DotText { x: 4; anchors.top: read.bottom; anchors.topMargin: 5; color: p.bright; text: p.message ? Dots.wrap("\"" + p.message + "\"", 15, 6) : "It is sealed." }
    }
    DotText { x: 4; y: 147; color: p.typed; text: ">" }
    Rectangle { x: 13; y: 147; width: 8; height: 8; color: p.typed; visible: p.cursorOn }
}
