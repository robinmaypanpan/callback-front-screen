import QtQuick 2.6
import "dots.js" as Dots

// Text in 8x8 characters, each dot drawn dotW by dotH pixels.
Canvas {
    property string text
    property color color: "white"
    property var ramp             // eight colors, top to bottom, instead of one
    property int dotW: 1
    property int dotH: dotW
    property int lineGap: 2
    readonly property var _lines: text.split("\n")
    width: { var n = 0; for (var i = 0; i < _lines.length; ++i) n = Math.max(n, _lines[i].length); return Math.max(1, n * 8 * dotW) }
    height: _lines.length * (8 * dotH + lineGap) - lineGap
    antialiasing: false
    smooth: false
    onTextChanged: requestPaint()
    onColorChanged: requestPaint()
    onRampChanged: requestPaint()
    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.fillStyle = color
        for (var l = 0; l < _lines.length; ++l)
            for (var i = 0; i < _lines[l].length; ++i) {
                var g = Dots.glyph(_lines[l].charAt(i))
                for (var y = 0; y < 8; ++y) {
                    var row = parseInt(g.substr(y * 2, 2), 16)
                    if (ramp) ctx.fillStyle = ramp[y]
                    for (var x = 0; x < 8; ++x)
                        if (row & (128 >> x))
                            ctx.fillRect((i * 8 + x) * dotW, l * (8 * dotH + lineGap) + y * dotH, dotW, dotH)
                }
            }
    }
}
