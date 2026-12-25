import QtQuick 2.6
import "when.js" as When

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
    property real clock: hour     // the hour with its minutes, 0 to 24
    property int year: 2026
    property int battery: 85
    property int bars: 4
    property int texts            // notifications waiting
    property string sender
    property string message
    property var list: []         // the newest three: { who, at }
    readonly property bool hasText: texts > 0
    // Music and other audio; a waiting message comes first.
    property bool music
    property string song
    property string artist
    property string cover
    property bool going: true     // not paused
    property int elapsed          // seconds
    property int length           // seconds, 0 if not known
    property bool onPanel         // on the front screen itself, not a preview
    property Component playScreen
    readonly property bool playing: music && !hasText && !arrived && playScreen !== null
    readonly property real progress: length > 0 ? Math.min(1, elapsed / length) : 0
    readonly property string playedText: When.length(elapsed)
    readonly property string lengthText: When.length(length)
    // Plugged in; calls, messages and audio come first.
    property bool charging
    property Component chargeScreen
    property bool low             // 15% or less, not plugged in
    property bool arrived         // just plugged in: for a moment, before all but calls
    readonly property bool powering: (arrived || (charging || low) && !hasText && !playing) && chargeScreen !== null
    readonly property bool covered: alarming || playing || powering
    // An alarm or a timer going off; only calls come first.
    property bool alarm
    property bool alarmSet        // an alarm is set for later
    property string alarmKind: "clock" // clock, timer or event
    property string alarmTitle         // its name, if it has one
    property Component alarmScreen
    readonly property bool alarming: alarm && alarmScreen !== null
    readonly property string alarmWord: alarmKind === "timer" ? "Timer" : alarmKind === "event" ? "Event" : "Alarm"
    readonly property bool beat: pulse % 4 < 2 // once a second, never faster
    // An incoming call, for a style that shows it its own way.
    property Component callScreen
    property string callerName
    property string callerNumber
    readonly property string caller: callerName !== "" ? callerName : callerNumber !== "" ? "Unknown" : "Withheld"
    property string callMode: "loading" // see CallBars
    property bool callMoves: true // lit is off during a call, so its screens keep their own time
    property int pulse            // moves the charging screens
    // How many of n cells to light: the real level, then one more each beat, and round again.
    function sweep(n) { var on = level(n); return low ? on : on >= n ? n : Math.min(n, on + pulse % (n - on + 4)) }
    // When low, what is left blinks slowly.
    function level(n) { return !low ? Math.round(n * battery / 100) : pulse % 8 < 5 ? Math.max(1, Math.round(n * battery / 100)) : 0 }
    property string tint: "c64"   // Classic C64's colors
    property int edge             // moves Side stripes up or down, to meet the printed ones
    // Dark on purpose: the panel shows dark blue far brighter than a PC does.
    property color screenBlue: "#100e30"
    property color lightBlue: "#7c78f0"
    property color ink: "white"
    property color accent: "#f5c000"
    readonly property var stripes: ["#eb0000", "#ff6800", "#f5c000", "#00c000", "#00a0fb"]
    width: 128
    height: 160
    clip: true
    onBlinkChanged: cursorOn = true
    onFlowChanged: shift = 0
    Loader { z: 1; anchors.fill: parent; sourceComponent: panel.alarming ? panel.alarmScreen : panel.playing ? panel.playScreen : panel.powering ? panel.chargeScreen : null }
    Timer { interval: 250; repeat: true; running: panel.lit && (panel.alarming || panel.powering && panel.battery < 100); onTriggered: ++panel.pulse }
    // Only while lit, to spare the battery.
    Timer { interval: 330; repeat: true; running: panel.lit && panel.blink; onTriggered: panel.cursorOn = !panel.cursorOn }
    Timer { interval: 180; repeat: true; running: panel.lit && panel.flow; onTriggered: panel.shift = (panel.shift + 4) % 5 }
}
