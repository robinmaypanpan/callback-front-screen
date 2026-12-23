import QtQuick 2.6

// The tape's bars, with the names in this style's own lettering.
Item {
    id: c
    property var panel
    readonly property int longest: panel.caller.split(" ").reduce(function(n, w) { return Math.max(n, w.length) }, 0)
    CallBars { anchors.fill: parent; stripes: c.panel.stripes; mode: c.panel.callMode; running: c.panel.callMoves }
    Rectangle { x: 8; y: 35; width: 112; height: 90; color: "black"
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 6; color: "#d8d8d8"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 10; text: "INCOMING CALL" }
        Text {
            x: 4; y: 22; width: 104; height: 46
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; lineHeight: 0.85
            color: "white"; font.family: "Microgramma Becker Bold Extd"; font.pixelSize: c.longest <= 6 && c.panel.caller.length <= 6 ? 24 : c.longest <= 8 ? 15 : 11
            text: c.panel.caller
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 70; color: "#ff6800"; font.family: "Microgramma Becker Med Extd"; font.pixelSize: 10; text: c.panel.callerNumber.slice(-14) }
    }
}
