import QtQuick 2.6
import "sketch.js" as Sketch
import "dots.js" as Dots

// One screen of a drawn style. art is the style's JavaScript file: back() paints
// what stands still, front() what moves and the words, and pace() says how often
// front() is painted again, so that a still screen costs nothing.
Rectangle {
    id: sketch
    property var panel
    property var art
    property string view: "clock" // clock, message, call, music, power or alarm
    property string look          // for a file that draws more than one style
    property int tick
    readonly property bool moves: view === "call" ? panel.callMoves : panel.lit && (view !== "music" || panel.going)
    // [milliseconds, how many times; 0: for as long as it shows]
    readonly property var pace: art.pace(view, look) || [0, 0]
    // Everything but the tick, as one string: when it changes, all is painted.
    readonly property string still: [view, look, panel.time, panel.ampm, panel.date, panel.battery, panel.bars, panel.texts, panel.sender, panel.message, panel.callerName, panel.callerNumber,
                                     panel.song, panel.artist, panel.length, panel.low, panel.alarmTitle, panel.alarmKind, panel.alarmSet, panel.edge, moves,
                                     Math.floor(view === "clock" || view === "message" ? panel.clock * 60 : view === "music" ? panel.progress * 50 : 0)].join("\n")
    readonly property int second: view === "music" ? panel.elapsed : 0
    color: "black"
    width: 128; height: 160

    function state() {
        var p = panel, pc = p.battery
        return {
            view: view, look: look, armed: p.alarmSet, tick: view === "call" && !panel.callMoves ? 13 : tick, moves: moves,
            time: p.time, ampm: p.ampm, date: p.date, year: p.year, hour: p.clock, battery: pc, bars: p.bars, edge: p.edge, panel: p.onPanel,
            who: Dots.plain(p.sender), message: Dots.plain(p.message), more: Math.max(0, p.texts - 1),
            caller: p.caller, plain: Dots.plain(p.caller), number: p.callerNumber.slice(-15),
            song: p.song, artist: Dots.plain(p.artist), played: p.playedText, length: p.length > 0 ? p.lengthText : "", done: p.length > 0 ? p.progress : 0.5,
            low: p.low, fill: p.low || pc >= 100 || !moves ? pc : Math.min(100, pc + tick * 1.5 % (115 - pc)),
            kind: p.alarmWord.toUpperCase(), title: p.alarmTitle || p.alarmWord, alarm: Dots.plain(p.alarmTitle || p.alarmWord).toUpperCase(), beat: tick % 4 < 2
        }
    }
    onStillChanged: { back.requestPaint(); front.requestPaint() }
    onTickChanged: front.requestPaint()
    onSecondChanged: front.requestPaint()
    onMovesChanged: tick = 0
    Timer { interval: sketch.pace[0]; repeat: true; running: sketch.moves && sketch.pace[0] > 0 && (sketch.pace[1] === 0 || sketch.tick < sketch.pace[1]); onTriggered: ++sketch.tick }

    Item {
        anchors.fill: parent
        layer.enabled: sketch.panel.onPanel
        layer.effect: ShaderEffect { property size size: Qt.size(128, 160); fragmentShader: Sketch.SEEN }
        Canvas { id: back; width: 128; height: 160; onPaint: { var c = getContext("2d"); c.reset(); sketch.art.back(c, sketch.state()) } }
        Canvas { id: front; width: 128; height: 160; onPaint: { var c = getContext("2d"); c.reset(); sketch.art.front(c, sketch.state()) } }
    }
}
