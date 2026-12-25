import QtQuick 2.6
import "dots.js" as Dots

// The clock and message over a maze.
Panel {
    id: p
    alarmScreen: Component { AlarmMaze { panel: p } }
    callScreen: Component { CallMaze { panel: p } }
    chargeScreen: Component { ChargeMaze { panel: p } }
    playScreen: Component { PlayMaze { panel: p } }
    color: screenBlue
    Maze { id: maze; anchors.fill: parent; color: "#3a36d0"; running: p.lit && p.draws && !p.covered }
    // Standing still, it's a new maze each time: drawn as the light goes out.
    onLitChanged: if (!lit && !draws) maze.renew()

    Item {
        visible: !p.hasText
        anchors.fill: parent
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 48; width: p.time.length > 4 ? 128 : 112; height: 56; color: p.screenBlue }
        DotText { id: now; anchors.horizontalCenter: parent.horizontalCenter; y: 54; color: "white"; dotW: 3; dotH: 4; text: p.time }
        DotText { anchors.left: now.left; anchors.leftMargin: 2; y: 91; color: "#f5c000"; text: p.date.slice(4) }
        DotText { anchors.right: now.right; anchors.rightMargin: p.alarmSet ? 15 : 3; y: 91; color: p.lightBlue; text: p.ampm }
        AlarmMark { panel: p; anchors.right: now.right; anchors.rightMargin: 3; y: 91; color: p.lightBlue }
    }
    Item {
        visible: p.hasText
        Rectangle { y: 8; width: 128; height: 24; color: p.screenBlue }
        DotText { id: small; x: 4; y: 12; color: "white"; dotW: 2; text: p.time }
        DotText { anchors.left: small.right; anchors.leftMargin: 4; y: 19; color: p.lightBlue; text: p.ampm }
        Rectangle { y: 40; width: 128; height: 104; color: p.screenBlue }
        DotText { x: 4; y: 46; color: "#f5c000"; text: Dots.plain(p.sender).slice(0, p.texts > 1 ? 11 : 15).toUpperCase() }
        DotText { visible: p.texts > 1; x: 125 - width; y: 46; color: p.lightBlue; text: "+" + (p.texts - 1) }
        DotText { x: 4; y: 60; color: "white"; lineGap: 3; text: Dots.wrap(p.message, 15, 7) }
    }
}
