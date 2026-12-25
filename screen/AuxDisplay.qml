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
                                   scores: "StyleScores.qml", desktop: "StyleDesktop.qml", sunrise: "StyleSunrise.qml", air: "StyleAir.qml",
                                   disc: "StyleDisc.qml", edges: "StyleEdges.qml", camcorder: "StyleCamcorder.qml",
                                   hills: "StyleHills.qml", board: "StyleBoard.qml", train: "StyleTrain.qml", rings: "StyleRings.qml" })
    readonly property string look: styles[style.value] ? style.value : "blue"
    readonly property var feed: feedLoader.status === Loader.Ready ? feedLoader.item : null
    readonly property var player: playerLoader.status === Loader.Ready ? playerLoader.item : null
    // How much of a notification to show: full, sender or hidden. The phone's
    // privacy mode always hides it.
    readonly property string detail: AccessPolicy.privacyModeActive ? "hidden" : String(messages.value)
    function named(isText, who, source) { return detail === "full" ? who : detail === "sender" ? source : isText ? "New text" : "New alert" }
    readonly property bool twelveHour: timeFormat.value === "12"
    readonly property date now: clock.time

    width: 128
    height: 160
    color: "black"

    ConfigurationValue { id: style; key: root.keys + "style"; defaultValue: "" } // not "blue": QML would make that a color
    ConfigurationValue { id: calls; key: root.keys + "calls"; defaultValue: "loading" }
    // Each style has its own; until 0.9 one setting served them all, and still
    // counts for a style that hasn't been set since.
    ConfigurationValue { id: cursorAll; key: root.keys + "cursor"; defaultValue: "on" }
    ConfigurationValue { id: stripesAll; key: root.keys + "stripes"; defaultValue: "still" }
    ConfigurationValue { id: cursor; key: root.keys + "cursor_" + root.look; defaultValue: cursorAll.value }
    ConfigurationValue { id: stripes; key: root.keys + "stripes_" + root.look; defaultValue: stripesAll.value }
    ConfigurationValue { id: tint; key: root.keys + "tint"; defaultValue: "c64" }
    ConfigurationValue { id: edge; key: root.keys + "edges_shift"; defaultValue: 0 }
    ConfigurationValue { id: music; key: root.keys + "music"; defaultValue: "on" }
    ConfigurationValue { id: power; key: root.keys + "charging"; defaultValue: "on" }
    ConfigurationValue { id: alarms; key: root.keys + "alarms"; defaultValue: "on" }
    ConfigurationValue { id: messages; key: root.keys + "messages"; defaultValue: "full" }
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

    // Plugging in lights the display and shows the charging screen for a moment.
    // Not when this file loads already plugged in: the status starts as unknown.
    readonly property int charger: batteryStatus.chargerStatus
    property int chargerBefore: -1
    onChargerChanged: {
        if (chargerBefore === 0 && charger === 1 && power.value !== "off") { arrival.restart(); light() }
        else if (charger !== 1) arrival.stop()
        chargerBefore = charger
    }
    Timer { id: arrival; interval: 7000 }
    // The home screen lights the display, not this file. Its privacy mode timer,
    // in AuxDisplayFeeder.qml, holds it lit for a second and then lets it go out
    // as usual. If that ever goes away, plugging in just doesn't light it.
    function light() {
        try { if (typeof privacyWake !== "undefined") privacyWake.restart() } catch (e) { console.warn("can't light the display:", e) }
    }

    // An alarm keeps the display lit until it is snoozed or stopped. A call does that itself.
    readonly property var ringer: ringerLoader.status === Loader.Ready ? ringerLoader.item : null
    readonly property bool alarm: !!ringer && ringer.ringing
    Timer { interval: 6000; repeat: true; triggeredOnStart: true; running: root.alarm && !root.ringing; onTriggered: root.light() }
    SimManager { id: sims }
    OfonoNetworkRegistration { id: network; modemPath: sims.activeModem }

    // On its own, so that a problem with it leaves the clock working.
    Loader { id: feedLoader; source: "TextFeed.qml" }
    Loader { id: ringerLoader; active: alarms.value !== "off"; source: "Ringer.qml" }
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
            p.edge = Qt.binding(function() { return Number(edge.value) || 0 })
            p.clock = Qt.binding(function() { return root.now.getHours() + root.now.getMinutes() / 60 })
            p.year = Qt.binding(function() { return root.now.getFullYear() })
            p.going = Qt.binding(function() { return !!root.player && root.player.going })
            p.callerName = Qt.binding(function() { return root.callerName })
            p.callerNumber = Qt.binding(function() { return root.callerNumber })
            p.callMode = Qt.binding(function() { return String(calls.value) })
            p.callMoves = Qt.binding(function() { return calls.value !== "still" })
            p.music = Qt.binding(function() { return !!root.player && root.player.active })
            p.song = Qt.binding(function() { return root.player ? root.player.title : "" })
            p.artist = Qt.binding(function() { return root.player ? root.player.artist : "" })
            p.cover = Qt.binding(function() { return root.player ? root.player.cover : "" })
            p.elapsed = Qt.binding(function() { return root.player ? root.player.elapsed : 0 })
            p.length = Qt.binding(function() { return root.player ? root.player.length : 0 })
            p.charging = Qt.binding(function() { return power.value !== "off" && batteryStatus.chargerStatus === BatteryStatus.Connected })
            p.alarm = Qt.binding(function() { return root.alarm })
            p.alarmSet = Qt.binding(function() { return !!root.ringer && root.ringer.armed })
            p.alarmKind = Qt.binding(function() { return root.ringer ? root.ringer.kind : "clock" })
            p.alarmTitle = Qt.binding(function() { return root.ringer && root.detail !== "hidden" ? root.ringer.title : "" })
            p.arrived = Qt.binding(function() { return arrival.running })
            p.low = Qt.binding(function() { return batteryStatus.chargerStatus !== BatteryStatus.Connected && batteryStatus.chargePercentage >= 0 && batteryStatus.chargePercentage <= 15 })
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
            p.sender = Qt.binding(function() { return root.feed ? root.named(root.feed.isText, root.feed.sender, root.feed.source) : "" })
            p.list = Qt.binding(function() {
                return (root.feed ? root.feed.list : []).map(function(e) {
                    return { who: root.named(e.isText, e.who, e.source), at: When.time(e.when, root.twelveHour, zero.value) }
                })
            })
            p.message = Qt.binding(function() { return root.detail === "full" && root.feed ? root.feed.message : "" })
        }
    }

    Loader {
        anchors.fill: parent
        active: root.ringing && panel.status === Loader.Ready
        sourceComponent: panel.item && panel.item.callScreen ? panel.item.callScreen : bars
    }
    Component {
        id: bars
        Call {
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
                                     + " alarm=" + ringerLoader.status + "," + alarm + "," + (ringer ? ringer.armed : "") + " charger=" + batteryStatus.chargerStatus + " player=" + playerLoader.status + " music=" + (player ? player.active + "," + (player.cover !== "") + "," + player.length : "")
    onReportChanged: state_.value = report
    Component.onCompleted: { chargerBefore = charger; state_.value = report }
}
