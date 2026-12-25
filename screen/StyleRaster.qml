import QtQuick 2.6
import "dots.js" as Dots

// A demo's title screen: shaded bars above and below, metal numbers.
Panel {
    id: p
    alarmScreen: Component { AlarmRaster { panel: p } }
    callScreen: Component { CallRaster { panel: p } }
    chargeScreen: Component { ChargeRaster { panel: p } }
    playScreen: Component { PlayRaster { panel: p; metal: p.metal } }
    color: "black"
    readonly property var metal: ["#ffffff", "#ffe808", "#ffc000", "#ff9000", "#ff6000", "#ff3800", "#ff1800", "#d00000"]
    RasterBars { y: p.hasText ? 3 : 6; width: 128; half: p.hasText ? 2 : 4; colors: p.stripes; shift: p.shift }
    RasterBars { y: p.hasText ? 132 : 109; width: 128; half: p.hasText ? 2 : 4; colors: p.stripes; shift: p.shift; flip: true }
    Item {
        visible: !p.hasText
        anchors.fill: parent
        DotText { anchors.horizontalCenter: parent.horizontalCenter; y: 56; ramp: p.metal; dotW: 3; dotH: 4; text: p.time }
        DotText { id: day; anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: p.alarmSet ? -7 : 0; y: 94; color: "#d8d8d8"; text: p.date + (p.ampm ? " " + p.ampm : "") }
        AlarmMark { panel: p; anchors.left: day.right; anchors.leftMargin: 5; y: 94; color: "#d8d8d8" }
    }
    Item {
        visible: p.hasText
        DotText { id: small; x: 4; y: 32; ramp: p.metal; dotW: 2; dotH: 2; text: p.time }
        DotText { anchors.left: small.right; anchors.leftMargin: 4; y: 39; color: "#d8d8d8"; text: p.ampm }
        DotText { x: 4; y: 54; color: "#f5c000"; text: Dots.plain(p.sender).slice(0, p.texts > 1 ? 11 : 14).toUpperCase() }
        DotText { visible: p.texts > 1; x: 123 - width; y: 54; color: "#d8d8d8"; text: "+" + (p.texts - 1) }
        DotText { x: 4; y: 67; color: "white"; text: Dots.wrap(p.message, 15, 6) }
    }
}
