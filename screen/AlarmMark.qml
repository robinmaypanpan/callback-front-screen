import QtQuick 2.6
import "dots.js" as Dots

// Shown while an alarm is set. It goes with the signal and battery, or outside
// AM and PM, never between them and the date.
Item {
    id: m
    property var panel
    property string kind: "bell"  // or clock, outside the C64 styles
    property color color: "white"
    visible: panel.alarmSet
    width: 9; height: 8
    Repeater { model: Dots.markRuns(m.kind); Rectangle { x: modelData[0]; y: modelData[1]; width: modelData[2]; height: 1; color: m.color } }
}
