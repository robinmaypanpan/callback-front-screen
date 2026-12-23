import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    // The first program anyone ever typed, with the alarm's name in it.
    readonly property int rows: Math.min(6, panel.pulse % 10)
    color: panel.screenBlue
    Rectangle { width: 128; height: 14; color: c.panel.lightBlue }
    DotText { x: 4; y: 3; color: c.panel.screenBlue; text: c.panel.alarmWord.toUpperCase() }
    DotText { x: 125 - width; y: 3; color: c.panel.screenBlue; text: c.panel.ampm }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 21; color: c.panel.ink; dotW: 3; dotH: 4; text: c.panel.time }
    Stripes { y: 58; width: 128; thick: 1; gap: 0; colors: c.panel.stripes; shift: 4 - Math.floor(c.panel.pulse / 2) % 5 }
    DotText { x: 4; y: 73; color: c.panel.lightBlue; text: "10 PRINT A$\n20 GOTO 10" }
    Column { x: 4; y: 97; spacing: 2; Repeater { model: c.rows; DotText { color: index === c.rows - 1 ? c.panel.ink : c.panel.accent; text: c.name.slice(0, 15).toUpperCase() } } }
}
