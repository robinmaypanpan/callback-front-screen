// The front screen's settings: dconf keys that frontscreen/qml/AuxDisplay.qml
// follows live. FrontPage loads this with a Loader, so that a phone without
// Nemo.Configuration gets a message instead of a page that won't open.
import QtQuick 2.0
import Nemo.Configuration 1.0

Item {
    readonly property string base: "/apps/callbackapps/frontscreen/"
    property alias style: styleKey.value
    property alias view: viewKey.value
    property alias calls: callsKey.value
    property alias cursor: cursorKey.value
    property alias stripes: stripesKey.value
    // An empty style means blue; a default of "blue" would turn into a color.
    ConfigurationValue { id: styleKey; key: base + "style"; defaultValue: "" }
    // Which QML file the phone shows; its default comes from the phone.
    ConfigurationValue { id: viewKey; key: "/desktop/lipstick-jolla-home/aux_display_view"; defaultValue: "" }
    ConfigurationValue { id: callsKey; key: base + "calls"; defaultValue: "loading" }
    ConfigurationValue { id: cursorKey; key: base + "cursor"; defaultValue: "on" }
    ConfigurationValue { id: stripesKey; key: base + "stripes"; defaultValue: "still" }
}
