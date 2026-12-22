import QtQuick 2.6

// Rainbow: the stripes fill up as the track plays.
Rectangle {
    id: play
    property var panel
    color: "black"
    Signal { x: 6; y: 6; bars: play.panel.bars; color: "#d8d8d8" }
    Text { x: 26; width: 58; horizontalAlignment: Text.AlignHCenter; y: 2; color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 12; text: play.panel.time }
    Text { anchors.right: parent.right; anchors.rightMargin: 6; y: 3; color: "#d8d8d8"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 11; text: play.panel.battery + "%" }
    Cover { x: 20; y: 20; width: 88; source: play.panel.cover; stamp: play.panel.song; onPanel: play.panel.onPanel }
    Stripes { y: 112; width: 128; colors: ["#08080f", "#08080f", "#08080f", "#08080f", "#08080f"] }
    Stripes { y: 112; width: Math.round(128 * play.panel.progress); colors: play.panel.stripes }
    Text {
        x: 5; width: 118; y: 128; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
        color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 11; text: play.panel.song
    }
    Marquee { x: 4; y: 146; width: 120; color: "#ff6800"; text: play.panel.artist; running: play.panel.lit }
}
