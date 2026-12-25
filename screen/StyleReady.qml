import QtQuick 2.6
import "dots.js" as Dots

// the start-up screen, border and all.
Panel {
    id: p
    alarmScreen: Component { AlarmReady { panel: p } }
    chargeScreen: Component { ChargeReady { panel: p } }
    playScreen: Component { PlayReady { panel: p } }
    color: lightBlue
    Rectangle { x: 6; y: 8; width: 116; height: 144; color: p.screenBlue }
    DotText { x: 12; y: 13; color: p.lightBlue; text: "CALLBACK 8020" }
    DotText { x: 12; y: 25; color: p.lightBlue; text: "BATTERY " + p.battery + "%" }
    DotText { x: 8; y: 41; color: p.lightBlue; text: "READY." }
    Item {
        visible: !p.hasText
        AlarmMark { panel: p; x: 111; y: 25; color: p.lightBlue }
        DotText { x: 8; y: 51; color: p.lightBlue; text: "PRINT TI$" }
        DotText { id: now; x: 12; y: 67; color: "white"; dotW: 2; dotH: 4; text: p.time }
        DotText { anchors.left: now.right; anchors.leftMargin: 4; y: 88; color: p.lightBlue; text: p.ampm }
        DotText { x: 8; y: 108; color: p.lightBlue; text: p.date }
        DotText { x: 8; y: 124; color: p.lightBlue; text: "READY." }
        Rectangle { x: 8; y: 134; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }
    Item {
        visible: p.hasText
        DotText { x: 8; y: 51; color: p.lightBlue; text: "LOAD\"NEW\",8" }
        DotText { x: 8; y: 67; color: "#f5c000"; text: p.sender + ":" }
        DotText { x: 8; y: 78; color: "white"; text: Dots.wrap(p.message, 14, 5) }
        DotText { x: 8; y: 138; color: p.lightBlue; text: p.time + (p.ampm ? " " + p.ampm : "") }
        Rectangle { x: p.ampm ? 76 : 52; y: 138; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }
}
