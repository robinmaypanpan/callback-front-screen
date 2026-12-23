import QtQuick 2.6
import "dots.js" as Dots
Rectangle {
    id: c
    property var panel
    readonly property string name: Dots.plain(panel.alarmTitle || panel.alarmWord)
    readonly property int step: 4 - Math.floor(panel.pulse / 2) % 5
    color: "black"
    Stripes { y: 5; width: 128; colors: c.panel.stripes; shift: c.step }
    Bell { anchors.horizontalCenter: parent.horizontalCenter; y: 26; panel: c.panel }
    Text { anchors.horizontalCenter: parent.horizontalCenter; y: 76; color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: 29; text: c.panel.time }
    Text { anchors.horizontalCenter: parent.horizontalCenter; y: 115; width: 122; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: "#ff6800"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 13; text: c.panel.alarmTitle || c.panel.alarmWord }
    Stripes { y: 141; width: 128; colors: c.panel.stripes; shift: 4 - c.step }
}
