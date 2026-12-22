import QtQuick 2.6

Rectangle {
    id: play
    property var panel
    color: "black"
    Rectangle { width: 128; height: 13; color: play.panel.green }
    DotText { x: 4; y: 3; color: "black"; text: play.panel.room.name }
    DotText { x: 125 - width; y: 3; color: "black"; text: play.panel.time + (play.panel.ampm ? " " + play.panel.ampm : "") }
    DotText { x: 4; y: 17; color: play.panel.green; text: "A band is here." }
    Cover { x: 26; y: 28; width: 76; look: "two"; light: play.panel.green; faint: play.panel.green; source: play.panel.cover; stamp: play.panel.song }
    DotText { x: 4; y: 109; color: play.panel.green; text: "They play" }
    Marquee { x: 4; y: 120; width: 120; center: false; color: play.panel.bright; text: play.panel.song; running: play.panel.lit }
    Marquee { x: 4; y: 131; width: 120; center: false; color: play.panel.green; text: "by " + play.panel.artist; visible: play.panel.artist !== ""; running: play.panel.lit }
    DotText { x: 4; y: 147; color: play.panel.typed; text: ">LISTEN" }
    Rectangle { x: 62; y: 147; width: 8; height: 8; color: play.panel.typed; visible: play.panel.cursorOn }
}
