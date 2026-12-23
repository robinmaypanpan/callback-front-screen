import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    // The bars swing up and down behind the bell.
    readonly property real swing: Math.sin(panel.pulse / 5)
    color: "black"
    RasterBars { y: 14 + 12 * c.swing; width: 128; half: 4; colors: c.panel.stripes }
    Bell { anchors.horizontalCenter: parent.horizontalCenter; y: 13; panel: c.panel; ink: "white"; shine: "#a0a0a0"; edge: "black" }
    Rectangle { y: 76; width: 128; height: 84; color: "black" }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 83; color: "white"; dotW: 3; dotH: 4; text: c.panel.time }
    DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 122; color: c.panel.beat ? "#f5c000" : "#ff6800"; text: c.name.slice(0, 15).toUpperCase() }
    Stripes { y: 141; width: 128; colors: c.panel.stripes }
}
