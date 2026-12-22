import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    property var metal
    color: "black"
    RasterBars { y: 2; width: 128; half: 2; colors: play.panel.stripes; shift: play.panel.shift }
    RasterBars { y: 133; width: 128; half: 2; colors: play.panel.stripes; shift: play.panel.shift; flip: true }
    Cover { x: 4; y: 30; width: 76; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    DotText { x: 85; y: 31; color: "white"; text: play.panel.time }
    DotText { x: 85; y: 43; color: "#909090"; text: play.panel.ampm }
    DotText { visible: play.panel.length > 0; x: 85; y: 86; color: "#f5c000"; text: play.panel.length < 3600 ? play.panel.playedText : Math.round(play.panel.progress * 100) + "%" }
    DotText { visible: play.panel.length > 0; x: 85; y: 98; color: "#909090"; text: play.panel.length < 3600 ? play.panel.lengthText : "" }
    Marquee { x: 4; y: 110; width: 120; ramp: play.metal; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 121; width: 120; color: "#d8d8d8"; text: play.panel.artist; running: play.panel.lit }
}
