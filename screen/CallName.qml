import QtQuick 2.6
import "dots.js" as Dots

// A caller's name, as large as fits: big on one line, or tall on up to two.
Column {
    id: name
    property string who
    property int room: 120
    property bool center: true
    property color color: "white"
    property var ramp
    readonly property bool big: Dots.plain(who).length * 16 <= room
    spacing: 4
    Repeater {
        model: Dots.wrap(name.who, Math.floor(name.room / (name.big ? 16 : 8)), name.big ? 1 : 2).split("\n")
        DotText { x: name.center ? Math.round((name.width - width) / 2) : 0; dotW: name.big ? 2 : 1; dotH: name.big ? 3 : 2; color: name.color; ramp: name.ramp; text: modelData }
    }
}
