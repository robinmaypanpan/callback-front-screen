import QtQuick 2.6

// The one-line maze program, 10 PRINT CHR$(205.5+RND(1)); : GOTO 10. While
// running, it prints along the bottom row, then everything moves up a row and
// the top row is used again at the bottom. Only the bottom row is redrawn.
Item {
    id: maze
    property color color
    property bool running
    readonly property int cols: Math.ceil(width / 8)
    readonly property int rows: Math.ceil(height / 8)
    property int first            // which row is at the top now
    clip: true

    function renew() { for (var i = 0; i < lines.count; ++i) lines.itemAt(i).fill() }
    function step() {
        var last = lines.itemAt((first + rows - 1) % rows)
        if (last.cells.length < cols) { last.add(); return }
        lines.itemAt(first).clear()
        first = (first + 1) % rows
    }

    Timer { interval: 70; repeat: true; running: maze.running && maze.visible; onTriggered: maze.step() }
    Repeater {
        id: lines
        model: maze.rows
        Canvas {
            property var cells: []
            function piece() { return Math.random() < 0.5 ? 0 : 1 }
            function fill() { var out = []; while (out.length < maze.cols) out.push(piece()); cells = out }
            function clear() { cells = [] }
            function add() { cells = cells.concat(piece()) }
            y: (index - maze.first + maze.rows) % maze.rows * 8
            width: maze.width; height: 8
            antialiasing: false
            smooth: false
            onCellsChanged: requestPaint()
            Component.onCompleted: fill()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = maze.color
                for (var c = 0; c < cells.length; ++c)
                    for (var i = 0; i < 8; ++i)
                        ctx.fillRect(c * 8 + (cells[c] ? i : 7 - i), i, (cells[c] ? i < 7 : i > 0) ? 2 : 1, 1)
            }
        }
    }
}
