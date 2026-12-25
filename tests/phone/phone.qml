import QtQuick 2.6
import Sailfish.Policy 1.0
import Nemo.Configuration 1.0
import org.nemomobile.lipstick 0.1
Item {
    id: t
    width: 128; height: 160
    property var root
    property var panel
    property var battery
    property var player
    property var note
    property var feed
    function check(name, got, want) { console.warn(JSON.stringify(got) === JSON.stringify(want) ? "ok" : "NOT OK", name, JSON.stringify(got)) }
    function has(o, test) { for (var i = 0; i < o.data.length; ++i) if (test(o.data[i])) return o.data[i]; return null }
    function conf(key, v) { Store.put(root.keys + key, v) }
    function shown() { return panel.alarming ? "alarm" : panel.playing ? "audio" : panel.powering ? (panel.low ? "low" : "charging") : panel.hasText ? "message" : "clock" }
    // The home screen's own timer, which lights the display.
    QtObject { id: privacyWake; property int count; function restart() { ++count } }
    Loader { id: l; source: "file:///q/AuxDisplay.qml" }
    Timer { interval: 700; running: true; onTriggered: {
        root = l.item; root.lit = true; feed = root.feed
        panel = has(root, function(o) { return o.item && o.item.hasText !== undefined }).item
        battery = has(root, function(o) { return o.chargerStatus !== undefined })
        player = has(root.player, function(o) { return o.metaData !== undefined })
        note = has(feed, function(o) { return o.userRemovable !== undefined })
        conf("style", "raster"); later.start() } }
    Timer { id: later; interval: 700; onTriggered: {
        panel = has(root, function(o) { return o.item && o.item.hasText !== undefined }).item
        check("message, all of it", [shown(), panel.sender, panel.message], ["message", "Alex", "Running late"])
        conf("messages", "sender")
        check("sender only", [panel.sender, panel.message, panel.list[0].who], ["Alex", "", "Alex"])
        conf("messages", "hidden")
        check("no details", [panel.sender, panel.message, panel.list[0].who], ["New text", "", "New text"])
        // An app's alert, with the telling part in its headline.
        note.category = "x-app"; note.appName = "Mail"; note.summary = "Test results"; feed.refresh()
        check("alert, no details", [panel.sender, panel.message], ["New alert", ""])
        conf("messages", "sender")
        check("alert, sender only", [panel.sender, panel.message, panel.list[0].who], ["Mail", "", "Mail"])
        note.appName = ""; feed.refresh()
        check("alert from no app, sender only", [panel.sender, panel.message, panel.list[0].who], ["New alert", "", "New alert"])
        conf("messages", "full")
        check("alert from no app, all of it", [panel.sender, panel.message], ["Test results", "Running late"])
        AccessPolicy.privacyModeActive = true
        check("privacy mode wins", [panel.sender, panel.message], ["New alert", ""])
        AccessPolicy.privacyModeActive = false
        battery.chargerStatus = 1
        check("plugged in: before a message, and lights up", [shown(), privacyWake.count], ["charging", 1])
        battery.chargerStatus = 0
        check("unplugged at once: the message again", shown(), "message")
        conf("charging", "off"); battery.chargerStatus = 1
        check("charging hidden: nothing on plugging in", [shown(), privacyWake.count], ["message", 1])
        battery.chargerStatus = 0; conf("charging", "on"); battery.chargerStatus = 1
        // Its moment over.
        has(root, function(o) { return o.interval === 7000 }).stop()
        player.metaData = { title: "Song", duration: 232000 }; player.playbackStatus = 1
        check("message before audio and charging", shown(), "message")
        feed.markAllSeen()
        check("then audio", shown(), "audio")
        conf("music", "off")
        check("then charging", [shown(), panel.battery], ["charging", 62])
        conf("charging", "off")
        check("charging hidden", shown(), "clock")
        battery.chargePercentage = 15
        check("low, but plugged in", shown(), "clock")
        battery.chargerStatus = 0
        check("low", shown(), "low")
        battery.chargePercentage = 16
        check("not low", shown(), "clock")
        battery.chargePercentage = -1
        check("level not known", shown(), "clock")
        // Alarms: due and with their window open, over everything but calls.
        var ring = root.ringer, layer = Lipstick.compositor.alarmLayer, soon = Math.round(Date.now() / 1000)
        var clock = has(ring, function(o) { return o.answers !== undefined })
        conf("messages", "full"); conf("charging", "on"); battery.chargePercentage = 62
        clock.answers = { get_attributes_by_cookie: { type: "clock", TITLE: "Gym" } }
        clock.alarm_triggers_changed({ 7: soon + 3600 })
        check("an alarm is set", panel.alarmSet, true)
        conf("alarms", "off")
        check("set, but alarms hidden", panel.alarmSet, false)
        conf("alarms", "on"); ring = root.ringer
        clock = has(ring, function(o) { return o.answers !== undefined })
        clock.answers = { get_attributes_by_cookie: { type: "countdown" } }
        clock.alarm_triggers_changed({ 9: soon + 600 })
        check("only a timer", panel.alarmSet, false)
        clock.answers = { get_attributes_by_cookie: { type: "clock", TITLE: "Gym" } }
        clock.alarm_triggers_changed({ 7: soon + 3600, 9: soon + 600 })
        check("a timer and an alarm", panel.alarmSet, true)
        clock.alarm_triggers_changed({})
        check("none left", panel.alarmSet, false)
        layer.window = t
        check("an alarm switched off early, some other window", [shown(), ring.ringing], ["clock", false])
        layer.window = null
        clock.alarm_triggers_changed({ 7: soon })
        clock.alarm_triggers_changed({ 7: soon + 86400 })
        check("due, no window yet", shown(), "clock")
        layer.window = t
        check("alarm", [shown(), panel.alarmKind, panel.alarmTitle], ["alarm", "clock", "Gym"])
        conf("messages", "hidden")
        check("alarm, no details", [panel.alarmTitle, panel.alarmWord], ["", "Alarm"])
        conf("messages", "full")
        battery.chargerStatus = 1
        check("plugging in doesn't cover it", shown(), "alarm")
        battery.chargerStatus = 0
        layer.window = null
        check("snoozed", shown(), "clock")
        clock.answers = { get_attributes_by_cookie: { type: "countdown" } }
        clock.alarm_triggers_changed({ 7: soon + 86400, 8: soon })
        layer.window = t; layer.callWindow = true
        clock.alarm_triggers_changed({ 7: soon + 86400 })
        check("a call's window is no alarm", shown(), "clock")
        layer.callWindow = false
        check("timer, once the call is over", [shown(), panel.alarmKind, panel.alarmTitle], ["alarm", "timer", ""])
        conf("alarms", "off")
        check("alarms hidden", shown(), "clock")
        layer.window = null; conf("alarms", "on")
        later2.start() } }
    // It lights the display, and stops asking once it is over.
    property int lights
    Timer { id: later2; interval: 100; onTriggered: {
        lights = privacyWake.count
        var ring = root.ringer
        ring.ringing = true; lit1.start() } }
    Timer { id: lit1; interval: 100; onTriggered: {
        check("an alarm lights up", privacyWake.count - lights, 1)
        root.ringer.ringing = false
        check("over", shown(), "clock")
        // The old shared settings, then one style's own.
        conf("stripes", "moving"); conf("cursor_raster", "off"); conf("stripes_blue", "still")
        styles.start() } }
    // Each style's own stripes and cursor.
    property int turn
    readonly property var turns: [["raster", [true, false]], ["blue", [false, true]], ["badge", [true, true]],
                                 ["hills"], ["board"], ["disc"], ["edges"], ["camcorder"], ["air"], ["sunrise"], ["train"], ["rings"]]
    Timer { id: styles; interval: 200; repeat: true; onTriggered: {
        if (turn > 0) { panel = has(root, function(o) { return o.item && o.item.hasText !== undefined }).item
            if (!turns[turn - 1][1]) check(turns[turn - 1][0] + ": drawn, with a call screen", [!!panel.art && !!panel.art.front, panel.callScreen !== null, panel.year > 2000], [true, true, true])
            else check(turns[turn - 1][0] + ": stripes move, cursor blinks", [panel.flow, panel.blink], turns[turn - 1][1]) }
        if (turn === turns.length) { Qt.quit(); return }
        conf("style", turns[turn][0]); ++turn } }
    Timer { interval: 9000; running: true; onTriggered: Qt.quit() }
}
