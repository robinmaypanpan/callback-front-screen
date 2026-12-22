import QtQuick 2.6
import "dots.js" as Dots

// One line of text that slides along when it doesn't fit.
Item {
    id: line
    property string text
    property alias color: dots.color
    property alias ramp: dots.ramp
    property bool center: true
    property bool running
    property int at: -4           // a pause before it moves off
    readonly property int cells: Math.floor(width / 8)
    readonly property string plain: Dots.plain(text)
    readonly property bool slides: plain.length > cells
    height: 8
    onPlainChanged: at = -4
    Timer { interval: 350; repeat: true; running: line.running && line.slides; onTriggered: line.at = line.at + 1 >= line.plain.length + 3 ? -4 : line.at + 1 }
    DotText {
        id: dots
        x: line.center && !line.slides ? Math.floor((line.width - width) / 2) : 0
        text: line.slides ? (line.plain + "   " + line.plain).substr(Math.max(0, line.at), line.cells) : line.plain
    }
}
