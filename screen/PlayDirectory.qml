import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: panel.screenBlue
    DotText { x: 4; y: 4; color: play.panel.lightBlue; text: "LOAD\"$\",8" }
    DotText { x: 4; y: 17; color: play.panel.lightBlue; text: "0" }
    Rectangle { x: 20; y: 16; width: 108; height: 10; color: play.panel.lightBlue }
    DotText { x: 22; y: 17; color: play.panel.screenBlue; text: "\"NOW PLAYING\"" }
    Cover { x: 4; y: 31; width: 72; look: "c64"; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    DotText { x: 83; y: 33; color: "white"; text: play.panel.time }
    DotText { x: 83; y: 46; color: play.panel.lightBlue; text: play.panel.ampm }
    DotText { visible: play.panel.length > 0; x: 83; y: 83; color: "#f5c000"; text: play.panel.length < 3600 ? play.panel.playedText : Math.round(play.panel.progress * 100) + "%" }
    DotText { visible: play.panel.length > 0; x: 83; y: 95; color: play.panel.lightBlue; text: play.panel.length < 3600 ? play.panel.lengthText : "" }
    Marquee { x: 4; y: 108; width: 120; center: false; color: "white"; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 120; width: 120; center: false; color: "#f5c000"; text: play.panel.artist; running: play.panel.lit }
    DotText { visible: play.panel.length > 0; x: 4; y: 132; color: play.panel.lightBlue; text: Math.round(play.panel.progress * 100) + " BLOCKS READ" }
    DotText { x: 4; y: 147; color: play.panel.lightBlue; text: "READY." }
    Rectangle { x: 53; y: 147; width: 8; height: 8; color: play.panel.lightBlue; visible: play.panel.cursorOn }
}
