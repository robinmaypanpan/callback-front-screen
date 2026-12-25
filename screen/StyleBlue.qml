import QtQuick 2.6
import "dots.js" as Dots

// Classic C64: C64 screen, big clock, and the newest unread text.
Panel {
    id: p
    alarmScreen: Component { AlarmBlue { panel: p } }
    chargeScreen: Component { ChargeBlue { panel: p } }
    playScreen: Component { PlayBlue { panel: p } }
    color: screenBlue
    // screen, lettering, clock and message, sender. Not color names, which QML
    // would turn into colors.
    readonly property var tints: ({
        c64: ["#100e30", "#7c78f0", "#ffffff", "#f5c000"],
        c128: ["#000000", "#38c828", "#c8ffb0", "#f5c000"],
        amber: ["#000000", "#ff7800", "#ffb800", "#ffffff"],
        ruby: ["#280000", "#ff5038", "#ffffff", "#f5c000"],
        plum: ["#180028", "#b060f0", "#ffffff", "#f5c000"],
        vic: ["#ffffff", "#0008a0", "#000050", "#b00000"]
    })
    readonly property var colors: tints[tint] || tints.c64
    screenBlue: colors[0]
    lightBlue: colors[1]
    ink: colors[2]
    accent: colors[3]

    // Status line
    Rectangle { width: 128; height: 14; color: p.lightBlue }
    DotText { x: 4; y: 3; color: p.screenBlue; text: p.date.slice(4) }
    Signal { x: 76; y: 3; bars: p.bars; color: p.screenBlue }
    AlarmMark { panel: p; visible: p.alarmSet && !p.hasText; x: 62; y: 3; color: p.screenBlue }
    DotText { x: 125 - width; y: 3; color: p.screenBlue; text: p.battery + "%" }

    // Clock
    DotText {
        id: now
        visible: !p.hasText
        anchors.horizontalCenter: parent.horizontalCenter; y: 38; color: p.ink; dotW: 3; dotH: 6; text: p.time
    }
    DotText {
        id: small
        visible: p.hasText
        anchors.horizontalCenter: parent.horizontalCenter; y: 20; color: p.ink; dotW: 2; dotH: 3; text: p.time
    }
    Stripes { y: p.hasText ? 48 : 101; width: 128; thick: p.hasText ? 1 : 2; gap: p.hasText ? 0 : 1; colors: p.stripes; shift: p.shift }

    DotText { visible: !p.hasText; anchors.right: now.right; anchors.rightMargin: 3; y: 90; color: p.lightBlue; text: p.ampm }
    DotText { visible: p.hasText; anchors.left: small.right; anchors.leftMargin: 4; y: 34; color: p.lightBlue; text: p.ampm }

    // Nothing waiting
    Item {
        visible: !p.hasText
        DotText { x: 4; y: 130; color: p.lightBlue; text: "READY." }
        Rectangle { x: 4; y: 141; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }

    // Newest text
    Item {
        visible: p.hasText
        DotText { x: 4; y: 59; color: p.accent; text: Dots.plain(p.sender).slice(0, p.texts > 1 ? 11 : 15).toUpperCase() }
        DotText { visible: p.texts > 1; x: 125 - width; y: 59; color: p.lightBlue; text: "+" + (p.texts - 1) }
        DotText { x: 4; y: 73; color: p.ink; lineGap: 3; text: Dots.wrap(p.message, 15, 7) }
    }
}
