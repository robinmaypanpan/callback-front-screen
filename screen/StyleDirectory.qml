import QtQuick 2.6
import "dots.js" as Dots

// a disk directory.
Panel {
    id: p
    alarmScreen: Component { AlarmDirectory { panel: p } }
    chargeScreen: Component { ChargeDirectory { panel: p } }
    playScreen: Component { PlayDirectory { panel: p } }
    color: screenBlue
    DotText { x: 4; y: 5; color: p.lightBlue; text: "LOAD\"$\",8" }
    Rectangle { x: 20; y: 19; width: 108; height: 10; color: p.lightBlue }
    DotText { x: 4; y: 20; color: p.lightBlue; text: "0" }
    DotText { x: 22; y: 20; color: p.screenBlue; text: "\"" + p.date + "\"" }
    DotText { id: now; anchors.horizontalCenter: parent.horizontalCenter; y: p.hasText ? 34 : 36; color: "white"; dotW: 3; dotH: p.hasText ? 2 : 4; text: p.time }
    DotText { anchors.right: now.right; anchors.rightMargin: 3; y: p.hasText ? 51 : 67; color: p.lightBlue; text: p.ampm }
    Item {
        visible: !p.hasText
        DotText { x: 4; y: p.alarmSet ? 80 : 82; color: p.lightBlue; text: p.battery + "  \"BATTERY\"" }
        DotText { x: 4; y: p.alarmSet ? 91 : 94; color: p.lightBlue; text: p.bars + "   \"SIGNAL\"" }
        DotText { x: 4; y: p.alarmSet ? 102 : 106; color: p.lightBlue; text: "0   \"ALERTS\"" }
        DotText { visible: p.alarmSet; x: 4; y: 113; color: "white"; text: "1   \"ALARM\"" }
        DotText { x: 4; y: p.alarmSet ? 128 : 126; color: p.lightBlue; text: "READY." }
        Rectangle { x: 4; y: p.alarmSet ? 139 : 137; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }
    Item {
        visible: p.hasText
        DotText { x: 4; y: 62; color: "#f5c000"; text: p.texts + " \"" + p.sender.replace(/^New (?=text$|alert$)/, "").slice(0, 7) + "\" NEW" }
        DotText { x: 4; y: 76; color: "white"; text: Dots.wrap(p.message, 15, 6) }
        DotText { x: 4; y: 142; color: p.lightBlue; text: "READY." }
        Rectangle { x: 54; y: 142; width: 8; height: 8; color: p.lightBlue; visible: p.cursorOn }
    }
}
