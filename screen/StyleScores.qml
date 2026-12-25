import QtQuick 2.6
import "dots.js" as Dots

// An arcade machine waiting for a coin; the score table is who has written.
Panel {
    id: p
    alarmScreen: Component { AlarmScores { panel: p } }
    callScreen: Component { CallScores { panel: p } }
    chargeScreen: Component { ChargeScores { panel: p } }
    playScreen: Component { PlayScores { panel: p } }
    color: "black"
    readonly property var table: list.length ? list : [{ who: sender, at: "" }]
    DotText { x: 4; y: 5; color: p.stripes[0]; text: "1UP" }
    DotText { x: 4; y: 15; color: "white"; text: p.battery }
    DotText { x: 60; y: 5; color: p.stripes[0]; text: "HI-SCORE" }
    DotText { x: 92; y: 15; color: "white"; text: "8020" }
    Item {
        visible: !p.hasText
        anchors.fill: parent
        AlarmMark { panel: p; x: 8 + 8 * String(p.battery).length; y: 15 }
        DotText { id: now; anchors.horizontalCenter: parent.horizontalCenter; y: 40; color: "white"; dotW: 3; dotH: 4; text: p.time }
        DotText { anchors.right: now.right; anchors.rightMargin: 3; y: 73; color: p.stripes[4]; text: p.ampm }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 98; color: p.stripes[2]; text: p.date }
        DotText { visible: p.cursorOn; anchors.horizontalCenter: parent.horizontalCenter; y: 121; color: p.stripes[3]; text: "INSERT COIN" }
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 144; color: "#909090"; text: "CREDIT 00" }
    }
    Item {
        visible: p.hasText
        DotText { x: 32; y: 31; color: p.stripes[4]; text: "NAME" }
        DotText { x: 92; y: 31; color: p.stripes[4]; text: "TIME" }
        Repeater {
            model: Math.min(3, p.table.length)
            Item {
                readonly property var entry: p.table[index] || ({ who: "", at: "" })
                readonly property color ink: p.stripes[2 - index]
                y: 43 + index * 12
                DotText { x: 4; color: ink; text: ["1ST", "2ND", "3RD"][index] }
                DotText { x: 32; color: ink; text: Dots.plain(entry.who).replace(/^New (?=text$|alert$)/, "").slice(0, entry.at ? 6 : 11).toUpperCase() }
                DotText { x: 124 - width; color: ink; visible: entry.at !== ""; text: entry.at }
            }
        }
        DotText { x: 4; y: 48 + Math.min(3, p.table.length) * 12; color: "white"; lineGap: 3; text: Dots.wrap(p.message, 15, 8 - Math.min(3, p.table.length)) }
        DotText { x: 4; y: 148; color: p.stripes[3]; text: p.time + (p.ampm ? " " + p.ampm : "") }
        DotText { visible: p.texts > p.table.length; x: 125 - width; y: 148; color: "#909090"; text: "+" + (p.texts - p.table.length) }
    }
}
