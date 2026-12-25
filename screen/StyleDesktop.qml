import QtQuick 2.6
import "dots.js" as Dots

// A black-and-white desktop with the clock and the message in windows.
Panel {
    id: p
    alarmScreen: Component { AlarmDesktop { panel: p } }
    callScreen: Component { CallDesktop { panel: p } }
    chargeScreen: Component { ChargeDesktop { panel: p } }
    playScreen: Component { PlayDesktop { panel: p } }
    color: "white"
    ink: "#080470"
    Checks { anchors.fill: parent }
    Rectangle { width: 128; height: 12; color: "white" }
    Rectangle { y: 12; width: 128; height: 1; color: "black" }
    DotText { x: 4; y: 2; color: "black"; text: p.date.slice(4) }
    Signal { x: 74; y: 2; bars: p.bars; color: "black" }
    AlarmMark { panel: p; visible: p.alarmSet && !p.hasText; x: 60; y: 2; color: "black" }
    DotText { x: 125 - width; y: 2; color: "black"; text: p.battery + "%" }

    DeskWindow {
        visible: !p.hasText
        x: 1; y: 44; width: 123; height: 74; title: "Clock"
        DotText { id: now; anchors.horizontalCenter: parent.horizontalCenter; y: p.ampm ? 9 : 14; color: p.ink; dotW: 3; dotH: 4; text: p.time }
        DotText { anchors.right: now.right; anchors.rightMargin: 3; y: 42; color: "black"; text: p.ampm }
    }
    DeskWindow {
        visible: p.hasText
        x: 2; y: 17; width: 121; height: 35; title: "Clock"
        DotText { id: small; x: 5; y: 3; color: p.ink; dotW: 2; text: p.time }
        DotText { anchors.left: small.right; anchors.leftMargin: 4; y: 10; color: "black"; text: p.ampm }
    }
    DeskWindow {
        visible: p.hasText
        x: 1; y: 59; width: 124; height: 96
        title: Dots.plain(p.sender).slice(0, p.texts > 1 ? 9 : 12)
        DotText { x: 2; y: 5; color: "black"; text: Dots.wrap(p.message, 15, p.texts > 1 ? 6 : 7) }
        Rectangle {
            visible: p.texts > 1
            x: 119 - width; y: 66; width: count.width + 8; height: 13; color: "white"; border.color: "black"
            DotText { id: count; x: 4; y: 3; color: "black"; text: "+" + (p.texts - 1) }
        }
    }
}
