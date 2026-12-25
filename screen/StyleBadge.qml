import QtQuick 2.6
import "dots.js" as Dots

// the phone's own menu lettering and the badge's stripes, on black.
Panel {
    id: p
    alarmScreen: Component { AlarmBadge { panel: p } }
    callScreen: Component { CallBadge { panel: p } }
    chargeScreen: Component { ChargeBadge { panel: p } }
    playScreen: Component { PlayBadge { panel: p } }
    color: "black"
    Signal { x: 6; y: 6; bars: p.bars; color: "#d8d8d8" }
    AlarmMark { panel: p; visible: p.alarmSet && !p.hasText; kind: "clock"; x: 27; y: 6; color: "#d8d8d8" }
    Text { anchors.right: parent.right; anchors.rightMargin: 6; y: 3; color: "#d8d8d8"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 11; text: p.battery + "%" }
    Text {
        id: now
        anchors.horizontalCenter: parent.horizontalCenter
        y: p.hasText ? 16 : p.ampm ? 40 : 46
        color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: p.hasText ? 24 : 31; text: p.time
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !p.hasText
        y: 110; color: "#d8d8d8"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 12; text: p.date
    }
    Text { visible: !p.hasText; anchors.right: now.right; anchors.rightMargin: 1; y: 72; color: "#d8d8d8"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 11; text: p.ampm }
    Stripes { y: p.hasText ? 47 : 90; width: 128; colors: p.stripes; shift: p.shift }
    Text { visible: p.hasText; x: 5; y: 64; color: "#ff6800"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 13; text: p.sender; width: more.visible ? more.x - 9 : 118; elide: Text.ElideRight }
    DotText { id: more; visible: p.texts > 1; x: 123 - width; y: 68; color: "#d8d8d8"; text: "+" + (p.texts - 1) }
    DotText { visible: p.hasText; x: 5; y: 84; color: "white"; text: Dots.wrap(p.message, 15, 7) }
}
