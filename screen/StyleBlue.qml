import QtQuick 2.6
import "dots.js" as Dots

// The candidate: C64 screen, big clock, and the newest unread text.
Panel {
    id: p
    color: screenBlue

    // Status line
    Rectangle { width: 128; height: 14; color: p.lightBlue }
    DotText { x: 4; y: 3; color: p.screenBlue; text: p.date.slice(4) }
    Signal { x: 76; y: 3; bars: p.bars; color: p.screenBlue }
    DotText { x: 125 - width; y: 3; color: p.screenBlue; text: p.battery + "%" }

    // Clock
    DotText {
        visible: !p.hasText
        anchors.horizontalCenter: parent.horizontalCenter; y: 38; color: "white"; dotW: 3; dotH: 6; text: p.time
    }
    DotText {
        visible: p.hasText
        anchors.horizontalCenter: parent.horizontalCenter; y: 20; color: "white"; dotW: 2; dotH: 3; text: p.time
    }
    Stripes { y: p.hasText ? 48 : 101; width: 128; thick: p.hasText ? 1 : 2; gap: p.hasText ? 0 : 1; colors: p.stripes; shift: p.shift }

    DotText { x: p.hasText ? 109 : 108; y: p.hasText ? 36 : 130; color: p.lightBlue; text: p.ampm }

    // Nothing waiting
    Item {
        visible: !p.hasText
        DotText { x: 4; y: 130; color: p.lightBlue; text: "READY." }
        Rectangle { x: 4; y: 141; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }

    // Newest text
    Item {
        visible: p.hasText
        DotText { x: 4; y: 59; color: "#f5c000"; text: Dots.plain(p.sender).slice(0, p.texts > 1 ? 11 : 15).toUpperCase() }
        DotText { visible: p.texts > 1; x: 125 - width; y: 59; color: p.lightBlue; text: "+" + (p.texts - 1) }
        DotText { x: 4; y: 73; color: "white"; lineGap: 3; text: Dots.wrap(p.message, 15, 7) }
    }
}
