import QtQuick 2.6

// What every front panel shows; the previews and the phone fill these in.
Rectangle {
    id: panel
    property bool lit: true
    property bool blink           // the cursor
    property bool flow            // colors run through the stripes
    property bool draws           // the maze draws itself
    property bool cursorOn: true
    property int shift
    property string time: "04:12"
    property string ampm         // "AM", "PM", or empty on 24-hour time
    property string date: "TUE 22 DEC"
    property int hour: 9
    property int battery: 85
    property int bars: 4
    property int texts            // notifications waiting
    property string sender
    property string message
    property var list: []         // the newest three: { who, at }
    readonly property bool hasText: texts > 0
    // Dark on purpose: the panel shows dark blue far brighter than a PC does.
    readonly property color screenBlue: "#100e30"
    readonly property color lightBlue: "#7c78f0"
    readonly property var stripes: ["#eb0000", "#ff6800", "#f5c000", "#00c000", "#00a0fb"]
    width: 128
    height: 160
    clip: true
    onBlinkChanged: cursorOn = true
    onFlowChanged: shift = 0
    // Only while lit, to spare the battery.
    Timer { interval: 330; repeat: true; running: panel.lit && panel.blink; onTriggered: panel.cursorOn = !panel.cursorOn }
    Timer { interval: 180; repeat: true; running: panel.lit && panel.flow; onTriggered: panel.shift = (panel.shift + 4) % 5 }
}
