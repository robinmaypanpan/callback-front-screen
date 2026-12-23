import QtQuick 2.6

// A bell that swings, or an hourglass for a timer, in big pixels.
Item {
    id: b
    property var panel
    property int cell: 3
    property color ink: "#f5c000"
    property color shine: "white"
    property color edge: "transparent" // an outline, over a busy background
    readonly property bool glass: panel.alarmKind === "timer"
    // Left, middle, right, middle: a full swing every two seconds.
    readonly property int swing: glass ? 0 : [-1, 0, 1, 0][Math.floor(panel.pulse / 2) % 4]
    readonly property var art: glass ? [
        "..#############..", "..#############..", "...#.........#...", "...#.........#...", "...##.......##...", "....##.....##....",
        ".....##...##.....", "......##o##......", "......##o##......", ".....##.o.##.....", "....##..o..##....", "...##..ooo..##...",
        "...#..ooooo..#...", "...#ooooooooo#...", "..#############..", "..#############.." ] : [
        "........#........", ".......###.......", "......#####......", ".....#######.....", "....#o#######....", "....#o#######....",
        "....#o#######....", "...##o########...", "...#o#########...", "...#o#########...", "..##o##########..", ".###############.",
        "#################", ".................", "......#####......", ".......###......." ]
    // Each row's runs of one color; the lower a row, the further it swings,
    // and the clapper goes the other way.
    readonly property var runs: {
        var out = []
        for (var y = 0; y < art.length; ++y) {
            var lean = y > 12 && !glass ? -swing * 3 : Math.round(-swing * y / 5)
            for (var x = 0; x < 17;) {
                var c = art[y][x], n = 1
                while (x + n < 17 && art[y][x + n] === c) ++n
                if (c !== ".") out.push({ x: x + lean, y: y, n: n, o: c === "o" })
                x += n
            }
        }
        return out
    }
    width: 17 * cell; height: 16 * cell
    Repeater { model: b.edge.a > 0 ? b.runs : []; Rectangle { x: (modelData.x - 1) * b.cell; y: (modelData.y - 1) * b.cell; width: (modelData.n + 2) * b.cell; height: 3 * b.cell; color: b.edge } }
    Repeater { model: b.runs; Rectangle { x: modelData.x * b.cell; y: modelData.y * b.cell; width: modelData.n * b.cell; height: b.cell; color: modelData.o ? b.shine : b.ink } }
}
