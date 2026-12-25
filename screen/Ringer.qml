import QtQuick 2.6
import Nemo.DBus 2.0
import org.nemomobile.lipstick 0.1

// An alarm, a timer or a calendar reminder going off: the phone's clock says
// which one was due, and the home screen has the alarm's window open until it is
// snoozed or stopped. Other windows there, such as emergency calls, have nothing due.
Item {
    id: ringer
    property bool ringing
    property string kind: "clock"      // clock, timer or event
    property string title
    property var waiting: ({})         // when each one is due, in seconds
    property var facts: ({})           // what each one is: { kind, title }
    property double wentOff: 0
    property bool armed                // an alarm is set, not only timers or reminders

    readonly property var windows: Lipstick.compositor ? Lipstick.compositor.alarmLayer : null
    readonly property bool open: !!windows && !!windows.window && !windows.callWindow
    onOpenChanged: if (open) start(); else ringing = false
    // The window and the news that one was due come in either order.
    function start() { if (open && Date.now() - wentOff < 15000) ringing = true }

    function count() { for (var c in waiting) if (facts[c] && facts[c].kind === "clock") { armed = true; return } armed = false }
    function tell(c) { kind = facts[c].kind; title = facts[c].title }
    function ask(c, now) {
        clock.typedCall("get_attributes_by_cookie", [{ type: "u", value: Number(c) }], function(a) {
            facts[c] = { kind: a.type === "countdown" ? "timer" : !a.type || a.type === "clock" ? "clock" : "event", title: String(a.TITLE || a.title || "") }
            if (now) tell(c)
            count()
        })
    }
    function take(map) {
        var now = Date.now() / 1000, due = ""
        // One that was due is gone, or, if it repeats, set for its next time.
        for (var c in waiting)
            if (waiting[c] < now + 60 && (map[c] === undefined || map[c] > waiting[c])) due = c
        waiting = map
        if (due) {
            kind = "clock"; title = ""
            if (facts[due]) tell(due); else ask(due, true)
            wentOff = Date.now()
            start()
        }
        var known = {}
        for (c in map) if (facts[c]) known[c] = facts[c]
        facts = known
        for (c in map) if (!facts[c]) ask(c, false)
        count()
    }

    DBusInterface {
        id: clock
        bus: DBus.SystemBus
        service: "com.nokia.time"
        path: "/com/nokia/time"
        iface: "com.nokia.time"
        signalsEnabled: true
        function alarm_triggers_changed(map) { ringer.take(map) }
        Component.onCompleted: call("get_alarm_triggers", [], function(map) { ringer.take(map) })
    }
}
