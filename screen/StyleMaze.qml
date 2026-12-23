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
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 54; color: "white"; dotW: 3; dotH: 4; text: p.time }
        DotText { x: 14; y: 91; color: "#f5c000"; text: p.date.slice(4) }
        DotText { x: 98; y: 91; color: p.lightBlue; text: p.ampm }
    }
    Item {
        visible: p.hasText
        Rectangle { y: 8; width: 128; height: 24; color: p.screenBlue }
        DotText { x: 4; y: 12; color: "white"; dotW: 2; text: p.time }
        DotText { x: 124 - width; y: 20; color: p.lightBlue; text: p.ampm }
        Rectangle { y: 40; width: 128; height: 104; color: p.screenBlue }
        DotText { x: 4; y: 46; color: "#f5c000"; text: Dots.plain(p.sender).slice(0, p.texts > 1 ? 11 : 15).toUpperCase() }
        DotText { visible: p.texts > 1; x: 125 - width; y: 46; color: p.lightBlue; text: "+" + (p.texts - 1) }
        DotText { x: 4; y: 60; color: "white"; lineGap: 3; text: Dots.wrap(p.message, 15, 7) }
    }
}
