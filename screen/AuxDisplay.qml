import QtQuick 2.6
import Nemo.Configuration 1.0
import Nemo.Time 1.0
import org.nemomobile.systemsettings 1.0
import QOfono 0.2
import Sailfish.Policy 1.0
import Sailfish.Telephony 1.0
import "when.js" as When

// The front screen. The home screen loads this file and sets lit, ringing,
// callerNumber and callerName; the style comes from a dconf key, live.
Rectangle {
    id: root

    property bool lit
    property bool ringing
    property string callerNumber
    property string callerName

    readonly property string keys: "/apps/callbackapps/frontscreen/"
    readonly property var styles: ({ blue: "StyleBlue.qml", badge: "StyleBadge.qml", ready: "StyleReady.qml", directory: "StyleDirectory.qml",
                                   raster: "StyleRaster.qml", maze: "StyleMaze.qml", adventure: "StyleAdventure.qml",
                                   scores: "StyleScores.qml", desktop: "StyleDesktop.qml" })
    readonly property var feed: feedLoader.status === Loader.Ready ? feedLoader.item : null
    readonly property var player: playerLoader.status === Loader.Ready ? playerLoader.item : null
    readonly property bool privacy: AccessPolicy.privacyModeActive
    readonly property bool twelveHour: timeFormat.value === "12"
    readonly property date now: clock.time

    width: 128
    height: 160
    color: "black"

    ConfigurationValue { id: style; key: root.keys + "style"; defaultValue: "" } // not "blue": QML would make that a color
    ConfigurationValue { id: calls; key: root.keys + "calls"; defaultValue: "loading" }
    ConfigurationValue { id: cursor; key: root.keys + "cursor"; defaultValue: "on" }
    ConfigurationValue { id: stripes; key: root.keys + "stripes"; defaultValue: "still" }
    ConfigurationValue { id: tint; key: root.keys + "tint"; defaultValue: "c64" }
    ConfigurationValue { id: music; key: root.keys + "music"; defaultValue: "on" }
    ConfigurationValue { id: maze; key: root.keys + "maze"; defaultValue: "moving" }
    ConfigurationValue { id: zero; key: root.keys + "zero"; defaultValue: "" }
    ConfigurationValue { id: dateOrder; key: root.keys + "date"; defaultValue: "day" }
    ConfigurationValue { id: timeFormat; key: "/sailfish/i18n/lc_timeformat24h"; defaultValue: "24" }
    // After a volume key, lit goes false while the display can still be seen, so
    // everything keeps going a little longer.
    readonly property bool awake: lit || linger.running
    onLitChanged: if (lit) linger.stop(); else linger.restart()
    Timer { id: linger; interval: 20000 }
    // Off while unlit, so lighting the display reads the time afresh.
    WallClock { id: clock; enabled: root.awake; updateFrequency: WallClock.Minute }
    BatteryStatus { id: batteryStatus }
    SimManager { id: sims }
    OfonoNetworkRegistration { id: network; modemPath: sims.activeModem }

    // On its own, so that a problem with it leaves the clock working.
    Loader { id: feedLoader; source: "TextFeed.qml" }
    Loader { id: playerLoader; active: music.value !== "off"; source: "Player.qml"; onLoaded: item.awake = Qt.binding(function() { return root.awake }) }

    Loader {
        id: panel
        anchors.fill: parent
        source: root.styles[style.value] || root.styles.blue
        onLoaded: {
            var p = item
            p.lit = Qt.binding(function() { return root.awake && !root.ringing })
            p.blink = Qt.binding(function() { return cursor.value === "on" })
            p.flow = Qt.binding(function() { return stripes.value === "moving" })
            p.onPanel = true
            p.tint = Qt.binding(function() { return String(tint.value) })
            p.music = Qt.binding(function() { return !!root.player && root.player.active })
            p.song = Qt.binding(function() { return root.player ? root.player.title : "" })
            p.artist = Qt.binding(function() { return root.player ? root.player.artist : "" })
            p.cover = Qt.binding(function() { return root.player ? root.player.cover : "" })
            p.elapsed = Qt.binding(function() { return root.player ? root.player.elapsed : 0 })
            p.length = Qt.binding(function() { return root.player ? root.player.length : 0 })
            p.draws = Qt.binding(function() { return maze.value !== "still" })
            p.time = Qt.binding(function() { return When.time(root.now, root.twelveHour, zero.value) })
            p.ampm = Qt.binding(function() { return When.ampm(root.now, root.twelveHour) })
            p.hour = Qt.binding(function() { return root.now.getHours() })
            p.date = Qt.binding(function() { return When.day(root.now, dateOrder.value) })
            p.battery = Qt.binding(function() { return Math.max(0, Math.min(100, batteryStatus.chargePercentage)) })
            p.bars = Qt.binding(function() {
                return network.status === "registered" || network.status === "roaming" ? Math.floor((network.strength + 19) / 20) : 0
            })
            p.texts = Qt.binding(function() { return root.feed ? root.feed.texts : 0 })
            p.sender = Qt.binding(function() { return root.privacy ? (root.feed && root.feed.isText ? "New text" : "New alert") : root.feed ? root.feed.sender : "" })
            p.list = Qt.binding(function() {
                return (root.feed ? root.feed.list : []).map(function(e) {
                    return { who: root.privacy ? (e.isText ? "New text" : "New alert") : e.who, at: When.time(e.when, root.twelveHour, zero.value) }
                })
            })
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
            ink: style.value === "" || style.value === "blue" ? panel.item.ink : "white"
            accent: style.value === "" || style.value === "blue" ? panel.item.accent : "#f5c000"
            soft: panel.item.lightBlue
            stripes: panel.item.stripes
            mode: calls.value
        }
    }

    // For checking over SSH: what is loaded, never any message.
    ConfigurationValue { id: state_; key: root.keys + "state" }
    readonly property string report: "style=" + style.value + " panel=" + panel.status + " feed=" + feedLoader.status
                                     + " lit=" + lit + " ringing=" + ringing + " texts=" + (feed ? feed.texts : -1)
                                     + " player=" + playerLoader.status + " music=" + (player ? player.active + "," + (player.cover !== "") + "," + player.length : "")
    onReportChanged: state_.value = report
    Component.onCompleted: state_.value = report
}
