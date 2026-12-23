import QtQuick 2.6

// Someone has put a coin in on the other side.
Rectangle {
    id: c
    property var panel
    property int step
    color: "black"
    Timer { interval: 250; repeat: true; running: c.panel.callMoves; onTriggered: ++c.step }
    DotText { x: 4; y: 5; color: c.panel.stripes[0]; text: "1UP" }
    DotText { x: 4; y: 15; color: "white"; text: "YOU" }
    DotText { x: 125 - width; y: 5; color: c.panel.stripes[4]; text: "2UP" }
    DotText { x: 125 - width; y: 15; color: "white"; text: c.step % 4 < 2 ? "JOINS" : "" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 34; color: c.panel.stripes[2]; lineGap: 3; text: "HERE COMES A" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 45; color: c.panel.stripes[1]; text: "NEW CHALLENGER!" }
    Repeater { model: 10; Rectangle { x: 6 + index * 12; y: 60; width: 9; height: 5; color: (index + c.step) % 5 < 2 ? c.panel.stripes[2] : "#282010" } }
    CallName { anchors.horizontalCenter: parent.horizontalCenter; y: 89 - height / 2; color: "white"; who: c.panel.caller.toUpperCase() }
    Repeater { model: 10; Rectangle { x: 6 + index * 12; y: 113; width: 9; height: 5; color: (9 - index + c.step) % 5 < 2 ? c.panel.stripes[2] : "#282010" } }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 126; color: c.panel.stripes[4]; text: c.panel.callerNumber.slice(-15) }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 145; color: c.panel.stripes[3]; text: "PRESS START" }
}
