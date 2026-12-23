import QtQuick 2.6

// Something in your pocket rings, and the player types what to do.
Rectangle {
    id: c
    property var panel
    property int step: 14
    color: "black"
    Timer { interval: 250; repeat: true; running: c.panel.callMoves; onTriggered: ++c.step }
    Rectangle { width: 128; height: 13; color: c.step % 4 < 2 ? c.panel.bright : c.panel.green }
    DotText { x: 4; y: 3; color: "black"; text: c.panel.room.name }
    DotText { x: 125 - width; y: 3; color: "black"; text: c.panel.time }
    DotText { x: 4; y: 20; color: c.panel.green; text: "Something in\nyour bag rings!\nThe caller is:" }
    CallName { center: false; x: 4; y: 72 - height / 2; color: c.panel.bright; who: c.panel.caller }
    DotText { x: 4; y: 97; color: c.panel.bright; text: c.panel.callerNumber.slice(-15) }
    DotText { x: 4; y: 118; color: c.panel.green; text: ["RING", "RING RING", "RING RING RING", ""][Math.floor(c.step / 2) % 4] }
    DotText { id: typed; x: 4; y: 147; color: c.panel.typed; text: ">" + "OPEN PHONE".slice(0, c.panel.callMoves ? Math.max(0, c.step % 24 - 3) : 10) }
    Rectangle { x: 6 + typed.width; y: 147; width: 8; height: 8; color: c.panel.typed; visible: c.step % 4 < 2 }
}
