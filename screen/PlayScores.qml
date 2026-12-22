import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: "black"
    DotText { x: 4; y: 5; color: play.panel.stripes[0]; text: "1UP" }
    DotText { x: 4; y: 15; color: "white"; text: play.panel.battery }
    DotText { x: 125 - width; y: 5; color: play.panel.stripes[0]; text: "BONUS TRACK" }
    DotText { x: 125 - width; y: 15; color: "white"; text: play.panel.time }
    Cover { x: 26; y: 28; width: 76; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    Marquee { x: 4; y: 109; width: 120; color: play.panel.stripes[2]; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 121; width: 120; color: play.panel.stripes[4]; text: play.panel.artist; running: play.panel.lit }
    Item {
        visible: play.panel.length > 0
        DotText { x: 4; y: 136; color: play.panel.stripes[3]; text: "TIME" }
        DotText { x: 125 - width; y: 136; color: play.panel.stripes[3]; text: play.panel.playedText }
        Repeater { model: 15; Rectangle { x: 4 + index * 8; y: 149; width: 6; height: 6; color: index < 15 * play.panel.progress ? play.panel.stripes[1] : "#282828" } }
    }
}
