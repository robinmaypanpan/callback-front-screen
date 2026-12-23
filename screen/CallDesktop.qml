import QtQuick 2.6

// A dialog box, with its button pressed in and out.
Item {
    id: c
    property var panel
    property int step
    readonly property bool down: step % 2 === 1
    Timer { interval: 600; repeat: true; running: c.panel.callMoves; onTriggered: ++c.step }
    Checks { anchors.fill: parent }
    Rectangle { width: 128; height: 12; color: "white" }
    Rectangle { y: 12; width: 128; height: 1; color: "black" }
    DotText { x: 4; y: 2; color: "black"; text: c.panel.time }
    DotText { x: 125 - width; y: 2; color: "black"; text: c.panel.battery + "%" }
    DeskWindow {
        x: 1; y: 26; width: 123; height: 122; title: "Phone"
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 8; color: "black"; text: "Incoming call" }
        CallName { room: 112; anchors.horizontalCenter: parent.horizontalCenter; y: 42 - height / 2; color: c.panel.ink; who: c.panel.caller }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 67; color: "black"; text: c.panel.callerNumber.slice(-14) }
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 83; width: 76; height: 20; color: "white"; border.color: "black"; border.width: 1
            Rectangle { x: 2; y: 2; width: 72; height: 16; color: c.down ? "black" : "white"; border.color: "black"; border.width: 1 }
            DotText { anchors.centerIn: parent; color: c.down ? "white" : "black"; text: "Answer" }
        }
    }
}
