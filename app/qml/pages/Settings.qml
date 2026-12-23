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
    property alias stripes_badge: stripes_badgeKey.value
    property alias stripes_blue: stripes_blueKey.value
    property alias stripes_raster: stripes_rasterKey.value
    property alias cursor_blue: cursor_blueKey.value
    property alias cursor_ready: cursor_readyKey.value
    property alias cursor_directory: cursor_directoryKey.value
    property alias cursor_adventure: cursor_adventureKey.value
    property alias cursor_scores: cursor_scoresKey.value
    property alias maze: mazeKey.value
    property alias tint: tintKey.value
    property alias edge: edgeKey.value
    property alias music: musicKey.value
    property alias messages: messagesKey.value
    property alias charging: chargingKey.value
    property alias alarms: alarmsKey.value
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
    ConfigurationValue { id: edgeKey; key: base + "edges_shift"; defaultValue: 0 }
    ConfigurationValue { id: chargingKey; key: base + "charging"; defaultValue: "on" }
    ConfigurationValue { id: alarmsKey; key: base + "alarms"; defaultValue: "on" }
    ConfigurationValue { id: messagesKey; key: base + "messages"; defaultValue: "full" }
    ConfigurationValue { id: musicKey; key: base + "music"; defaultValue: "on" }
    ConfigurationValue { id: mazeKey; key: base + "maze"; defaultValue: "moving" }
    ConfigurationValue { id: stripesKey; key: base + "stripes"; defaultValue: "still" }
    // Each style has its own; one it has never saved follows the setting that
    // all of them shared until 0.9.
    ConfigurationValue { id: stripes_badgeKey; key: base + "stripes_badge"; defaultValue: stripesKey.value }
    ConfigurationValue { id: stripes_blueKey; key: base + "stripes_blue"; defaultValue: stripesKey.value }
    ConfigurationValue { id: stripes_rasterKey; key: base + "stripes_raster"; defaultValue: stripesKey.value }
    ConfigurationValue { id: cursor_blueKey; key: base + "cursor_blue"; defaultValue: cursorKey.value }
    ConfigurationValue { id: cursor_readyKey; key: base + "cursor_ready"; defaultValue: cursorKey.value }
    ConfigurationValue { id: cursor_directoryKey; key: base + "cursor_directory"; defaultValue: cursorKey.value }
    ConfigurationValue { id: cursor_adventureKey; key: base + "cursor_adventure"; defaultValue: cursorKey.value }
    ConfigurationValue { id: cursor_scoresKey; key: base + "cursor_scores"; defaultValue: cursorKey.value }
}
