import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: panel.lightBlue
    Rectangle { x: 6; y: 8; width: 116; height: 144; color: play.panel.screenBlue }
    DotText { x: 9; y: 12; color: play.panel.lightBlue; text: "LOAD\"SONG\",8" }
    DotText { x: 9; y: 22; color: play.panel.lightBlue; text: "PLAYING" }
    DotText { x: 120 - width; y: 22; color: "white"; text: play.panel.time }
    Cover { x: 28; y: 34; width: 72; look: "c64"; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    Marquee { x: 8; y: 111; width: 112; color: "white"; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 8; y: 122; width: 112; color: "#f5c000"; text: play.panel.artist; running: play.panel.lit }
    DotText { x: 8; y: 138; color: play.panel.lightBlue; text: "READY." }
    Rectangle { x: 57; y: 138; width: 8; height: 8; color: play.panel.lightBlue; visible: play.panel.cursorOn }
    DotText { visible: play.panel.length > 0 && play.panel.length < 3600; x: 120 - width; y: 138; color: play.panel.lightBlue; text: play.panel.playedText }
}
