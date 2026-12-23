import QtQuick 2.6

// Light ripples out through the maze from the caller's name.
Rectangle {
    id: c
    property var panel
    property int step
    color: panel.screenBlue
    Timer { interval: 125; repeat: true; running: c.panel.callMoves; onTriggered: ++c.step }
    Maze { anchors.fill: parent; color: "#f5c000" }
    // One frame inside another, over the maze: the clearer a frame, the brighter it is there.
    Repeater {
        model: 7
        Rectangle {
            readonly property int phase: (index - c.step % 7 + 7) % 7
            anchors.centerIn: parent
            width: 112 + 16 * (index + 1); height: 72 + 16 * (index + 1)
            color: "transparent"
            border.width: 8
            border.color: Qt.rgba(c.color.r, c.color.g, c.color.b, [0, 0.5, 0.85, 0.94, 0.94, 0.94, 0.94][phase])
        }
    }
    Rectangle { anchors.centerIn: parent; width: 112; height: 72; color: c.color
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 3; color: c.panel.lightBlue; text: "INCOMING CALL" }
        CallName { room: 112; anchors.horizontalCenter: parent.horizontalCenter; y: 36 - height / 2; color: "white"; who: c.panel.caller.toUpperCase() }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 61; color: "#f5c000"; text: c.panel.callerNumber.slice(-13) }
    }
}
