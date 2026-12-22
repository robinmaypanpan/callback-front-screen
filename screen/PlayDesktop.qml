import QtQuick 2.6

Item {
    id: play
    property var panel
    Checks { anchors.fill: parent }
    Rectangle { width: 128; height: 12; color: "white" }
    Rectangle { y: 12; width: 128; height: 1; color: "black" }
    DotText { x: 4; y: 2; color: "black"; text: play.panel.time + (play.panel.ampm ? " " + play.panel.ampm : "") }
    DotText { x: 125 - width; y: 2; color: "black"; text: play.panel.battery + "%" }
    DeskWindow {
        x: 1; y: 17; width: 123; height: 138; title: "Player"
        Rectangle { x: 22; y: 3; width: 78; height: 78; color: "black" }
        Cover { x: 23; y: 4; width: 76; look: "two"; source: play.panel.cover; stamp: play.panel.song }
        Marquee { x: 2; y: 86; width: 120; color: play.panel.ink; text: play.panel.song; running: play.panel.lit }
        Marquee { x: 2; y: 97; width: 120; color: "black"; text: play.panel.artist; running: play.panel.lit }
        Item {
            visible: play.panel.length > 0
            x: 5; y: 109; width: 112; height: 10
            Checks { anchors.fill: parent }
            Rectangle { anchors.fill: parent; color: "transparent"; border.color: "black" }
            Rectangle { x: Math.round(102 * play.panel.progress); width: 10; height: 10; color: "white"; border.color: "black" }
        }
    }
}
