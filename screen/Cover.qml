import QtQuick 2.6
import "covers.js" as Covers

// A cover, drawn once for each track. look: "full", "c64" (its 16 colors),
// or "two" (dots of light on dark).
Rectangle {
    id: cover
    property string source        // "sample" for the app's own stand-in
    property string stamp         // changes with the track: some players reuse one file
    property string look: "full"
    property bool onPanel         // corrects for the front screen's bright dark shades
    property color dark: "black"
    property color light: "white"
    property color faint: "#909090"
    property string file          // what is loaded now
    property int turn
    property bool shown
    height: width
    color: "black"

    // A new address each time, so that a reused file is read again.
    function reload() {
        if (file) canvas.unloadImage(file)
        file = ""; shown = false; later.restart()
    }
    onSourceChanged: reload()
    onStampChanged: reload()
    Component.onCompleted: reload()
    // The player may still be writing the file.
    Timer {
        id: later
        interval: 250
        onTriggered: {
            if (cover.source === "") return
            if (cover.source === "sample") { cover.shown = true; canvas.requestPaint(); return }
            cover.file = cover.source + "#" + ++cover.turn
            canvas.loadImage(cover.file)
            canvas.ready()
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: false
        smooth: false
        opacity: cover.shown ? 1 : 0
        function ready() { if (cover.file !== "" && isImageLoaded(cover.file)) { cover.shown = true; requestPaint() } }
        onImageLoaded: ready()
        onPaint: {
            var ctx = getContext("2d"), n = Math.round(width)
            ctx.reset()
            if (!cover.shown) return
            var out = []
            if (cover.file === "") Covers.sample(out, n)
            else {
                var from = ctx.createImageData(cover.file)
                Covers.shrink(from.data, from.width, from.height, out, n)
            }
            Covers.recolor(out, n, cover.look, cover.onPanel, [cover.dark, cover.light].map(function(c) { return [c.r * 255, c.g * 255, c.b * 255] }))
            // Dot by dot, in runs of one color: putImageData draws nothing here.
            for (var y = 0; y < n; ++y)
                for (var x = 0, end; x < n; x = end) {
                    var o = 4 * (y * n + x)
                    for (end = x + 1; end < n; ++end) {
                        var e = 4 * (y * n + end)
                        if (out[e] !== out[o] || out[e + 1] !== out[o + 1] || out[e + 2] !== out[o + 2]) break
                    }
                    ctx.fillStyle = "rgb(" + Math.round(out[o]) + "," + Math.round(out[o + 1]) + "," + Math.round(out[o + 2]) + ")"
                    ctx.fillRect(x, y, end - x, 1)
                }
        }
    }
    DotText { visible: !cover.shown; anchors.centerIn: parent; color: cover.faint; text: "NO\nCOVER" }
}
