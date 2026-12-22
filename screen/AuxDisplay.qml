import QtQuick 2.6
import Nemo.Configuration 1.0
import Nemo.Time 1.0
import org.nemomobile.systemsettings 1.0
import QOfono 0.2
import Sailfish.Policy 1.0
import Sailfish.Telephony 1.0

// The front screen. The home screen loads this file and sets lit, ringing,
// callerNumber and callerName; the style comes from a dconf key, live.
Rectangle {
    id: root

    property bool lit
    property bool ringing
    property string callerNumber
    property string callerName

    readonly property string keys: "/apps/callbackapps/frontscreen/"
    readonly property var styles: ({ blue: "StyleBlue.qml", badge: "StyleBadge.qml", ready: "StyleReady.qml", directory: "StyleDirectory.qml" })
    readonly property var feed: feedLoader.status === Loader.Ready ? feedLoader.item : null
    readonly property bool privacy: AccessPolicy.privacyModeActive
    readonly property bool twelveHour: timeFormat.value === "12"
    readonly property date now: clock.time

    function two(n) { return (n < 10 ? "0" : "") + n }

    width: 128
    height: 160
    color: "black"

    ConfigurationValue { id: style; key: root.keys + "style"; defaultValue: "" } // not "blue": QML would make that a color
    ConfigurationValue { id: calls; key: root.keys + "calls"; defaultValue: "loading" }
    ConfigurationValue { id: cursor; key: root.keys + "cursor"; defaultValue: "on" }
    ConfigurationValue { id: stripes; key: root.keys + "stripes"; defaultValue: "still" }
    ConfigurationValue { id: timeFormat; key: "/sailfish/i18n/lc_timeformat24h"; defaultValue: "24" }
    // Off while unlit, so lighting the display reads the time afresh.
    WallClock { id: clock; enabled: root.lit; updateFrequency: WallClock.Minute }
    BatteryStatus { id: batteryStatus }
    SimManager { id: sims }
    OfonoNetworkRegistration { id: network; modemPath: sims.activeModem }

    // On its own, so that a problem with it leaves the clock working.
    Loader { id: feedLoader; source: "TextFeed.qml" }

    Loader {
        id: panel
        anchors.fill: parent
        source: root.styles[style.value] || root.styles.blue
        onLoaded: {
            var p = item
            p.lit = Qt.binding(function() { return root.lit && !root.ringing })
            p.blink = Qt.binding(function() { return cursor.value === "on" })
            p.flow = Qt.binding(function() { return stripes.value === "moving" })
            p.time = Qt.binding(function() {
                var h = root.now.getHours()
                return (root.twelveHour ? h % 12 || 12 : root.two(h)) + ":" + root.two(root.now.getMinutes())
            })
            p.ampm = Qt.binding(function() { return !root.twelveHour ? "" : root.now.getHours() < 12 ? "AM" : "PM" })
            p.date = Qt.binding(function() {
                return ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"][root.now.getDay()] + " " + root.two(root.now.getDate()) + " "
                     + ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"][root.now.getMonth()]
            })
            p.battery = Qt.binding(function() { return Math.max(0, Math.min(100, batteryStatus.chargePercentage)) })
            p.bars = Qt.binding(function() {
                return network.status === "registered" || network.status === "roaming" ? Math.floor((network.strength + 19) / 20) : 0
            })
            p.texts = Qt.binding(function() { return root.feed ? root.feed.texts : 0 })
            p.sender = Qt.binding(function() { return root.privacy ? (root.feed && root.feed.isText ? "New text" : "New alert") : root.feed ? root.feed.sender : "" })
            p.message = Qt.binding(function() { return root.privacy || !root.feed ? "" : root.feed.message })
        }
    }

    Loader {
        anchors.fill: parent
        active: root.ringing && panel.status === Loader.Ready
        sourceComponent: Call {
            callerNumber: root.callerNumber
            callerName: root.callerName
            back: panel.item.color === Qt.rgba(0, 0, 0, 1) ? "black" : panel.item.screenBlue
            soft: panel.item.lightBlue
            stripes: panel.item.stripes
            mode: calls.value
        }
    }

    // For checking over SSH: what is loaded, never any message.
    ConfigurationValue { id: state_; key: root.keys + "state" }
    readonly property string report: "style=" + style.value + " panel=" + panel.status + " feed=" + feedLoader.status
                                     + " lit=" + lit + " ringing=" + ringing + " texts=" + (feed ? feed.texts : -1)
    onReportChanged: state_.value = report
    Component.onCompleted: state_.value = report
}
