import QtQuick 2.6

// The bars behind an incoming call. "loading": bands of random height that
// jump about, as a C64's border did while a tape loaded. "rolling": they glide
// upward. "still": they don't move.
Item {
    id: bars
    property var stripes
    property string mode: "loading"
    property bool running: true
    property int rowHeight: 4
    readonly property int rows: Math.ceil(height / rowHeight)
    property var shown: []

    function jump() {
        var out = [], last = -1
        while (out.length < rows) {
            var c = Math.floor(Math.random() * 4)
            if (c >= last && last >= 0) ++c   // never the same color twice running
            last = c
            for (var n = 1 + Math.floor(Math.random() * 5); n > 0; --n) out.push(c)
        }
        shown = out
    }
    function roll() { var out = shown.slice(1); out.push(shown[0]); shown = out }
    function reset() {
        if (mode === "loading") { jump(); return }
        var out = []
        for (var i = 0; i < rows; ++i) out.push(Math.floor(i / 2) % 5)
        shown = out
    }

    onModeChanged: reset()
    Component.onCompleted: reset()

    Timer {
        interval: bars.mode === "loading" ? 80 : 60
        repeat: true
        running: bars.running && bars.visible && bars.mode !== "still"
        onTriggered: bars.mode === "loading" ? bars.jump() : bars.roll()
    }
    Repeater {
        model: bars.rows
        Rectangle { y: index * bars.rowHeight; width: bars.width; height: bars.rowHeight; color: bars.stripes[bars.shown[index] || 0] }
    }
}
