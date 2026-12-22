import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: panel.screenBlue
    Maze { anchors.fill: parent; color: "#3a36d0"; running: play.panel.lit && play.panel.draws }
    Rectangle { x: 23; y: 15; width: 82; height: 82; color: "white" }
    Cover { x: 24; y: 16; width: 80; look: "c64"; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    Rectangle { y: 104; width: 128; height: 40; color: play.panel.screenBlue }
    Marquee { x: 4; y: 107; width: 120; color: "white"; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 119; width: 120; color: "#f5c000"; text: play.panel.artist; running: play.panel.lit }
    DotText { visible: play.panel.length > 0 && play.panel.length < 3600; x: 4; y: 133; color: play.panel.lightBlue; text: play.panel.playedText }
    DotText { x: 125 - width; y: 133; color: play.panel.lightBlue; text: play.panel.time + (play.panel.ampm ? " " + play.panel.ampm : "") }
}
