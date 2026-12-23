import QtQuick 2.6
import "dots.js" as Dots

// An incoming call, for the styles without a screen of their own: the colored bars of a tape loading.
Item {
    id: call
    property string callerNumber
    property string callerName
    property color back
    property color soft
    property color ink: "white"
    property color accent: "#f5c000"
    property var stripes
    property string mode: "loading"   // see CallBars
    property bool running: true
    width: 128; height: 160
    CallBars { anchors.fill: parent; stripes: call.stripes; mode: call.mode; running: call.running }
    Rectangle { x: 8; y: 35; width: 112; height: 90; color: call.back }
    DotText { x: 12; y: 43; color: call.soft; text: "INCOMING CALL" }
    DotText {
        readonly property string who: call.callerName !== "" ? call.callerName : call.callerNumber !== "" ? "UNKNOWN" : "WITHHELD"
        readonly property bool big: who.length <= 6
        x: 12; y: 61; color: call.ink; dotW: big ? 2 : 1; dotH: big ? 3 : 2; text: Dots.wrap(who.toUpperCase(), big ? 6 : 13, 2)
    }
    DotText { x: 12; y: 107; color: call.accent; text: call.callerNumber.slice(-13) }
}
