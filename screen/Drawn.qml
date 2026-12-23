import QtQuick 2.6

// A style drawn by a JavaScript file (see Sketch).
Panel {
    id: p
    property var art
    property string look          // for a file that draws more than one style
    color: "black"
    alarmScreen: Component { Sketch { panel: p; art: p.art; look: p.look; view: "alarm" } }
    chargeScreen: Component { Sketch { panel: p; art: p.art; look: p.look; view: "power" } }
    playScreen: Component { Sketch { panel: p; art: p.art; look: p.look; view: "music" } }
    callScreen: Component { Sketch { panel: p; art: p.art; look: p.look; view: "call" } }
    Loader { active: !p.covered; anchors.fill: parent; sourceComponent: Component { Sketch { panel: p; art: p.art; look: p.look; view: p.hasText ? "message" : "clock" } } }
}
