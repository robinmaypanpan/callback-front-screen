// The front screen's settings: dconf keys that frontscreen/qml/AuxDisplay.qml
// follows live. FrontPage loads this with a Loader, so that a phone without
// Nemo.Configuration gets a message instead of a page that won't open.
import QtQuick 2.0
import Nemo.Configuration 1.0

Item {
    readonly property string base: "/apps/callbackapps/frontscreen/"
    property alias style: styleKey.value
    property alias zero: zeroKey.value
    property alias date: dateKey.value
    readonly property string phoneHours: String(phoneKey.value)
    property alias view: viewKey.value
    property alias calls: callsKey.value
    property alias cursor: cursorKey.value
    property alias stripes: stripesKey.value
    property alias maze: mazeKey.value
    property alias tint: tintKey.value
    property alias music: musicKey.value
    // An empty style means blue; a default of "blue" would turn into a color.
    ConfigurationValue { id: styleKey; key: base + "style"; defaultValue: "" }
    ConfigurationValue { id: zeroKey; key: base + "zero"; defaultValue: "" }
    ConfigurationValue { id: dateKey; key: base + "date"; defaultValue: "day" }
    ConfigurationValue { id: phoneKey; key: "/sailfish/i18n/lc_timeformat24h"; defaultValue: "24" }
    // Which QML file the phone shows; its default comes from the phone.
    ConfigurationValue { id: viewKey; key: "/desktop/lipstick-jolla-home/aux_display_view"; defaultValue: "" }
    ConfigurationValue { id: callsKey; key: base + "calls"; defaultValue: "loading" }
    ConfigurationValue { id: cursorKey; key: base + "cursor"; defaultValue: "on" }
    ConfigurationValue { id: tintKey; key: base + "tint"; defaultValue: "c64" }
    ConfigurationValue { id: musicKey; key: base + "music"; defaultValue: "on" }
    ConfigurationValue { id: mazeKey; key: base + "maze"; defaultValue: "moving" }
    ConfigurationValue { id: stripesKey; key: base + "stripes"; defaultValue: "still" }
}
