import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: panel.screenBlue
    Rectangle { width: 128; height: 14; color: play.panel.lightBlue }
    DotText { x: 4; y: 3; color: play.panel.screenBlue; text: play.panel.time }
    Signal { x: 62; y: 3; bars: play.panel.bars; color: play.panel.screenBlue }
    DotText { x: 125 - width; y: 3; color: play.panel.screenBlue; text: play.panel.battery + "%" }
    Rectangle { x: 18; y: 19; width: 92; height: 92; color: play.panel.lightBlue }
    Cover { x: 20; y: 21; width: 88; look: "c64"; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    Marquee { x: 4; y: 116; width: 120; color: play.panel.ink; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 128; width: 120; color: play.panel.accent; text: play.panel.artist; running: play.panel.lit }
    Item {
        visible: play.panel.length > 0
        Rectangle { x: 4; y: 142; width: 120; height: 3; color: play.panel.lightBlue; opacity: 0.4 }
        Rectangle { x: 4; y: 142; width: Math.round(120 * play.panel.progress); height: 3; color: play.panel.ink }
        DotText { x: 4; y: 149; color: play.panel.lightBlue; text: play.panel.playedText }
        DotText { x: 125 - width; y: 149; color: play.panel.lightBlue; text: play.panel.lengthText }
    }
}
