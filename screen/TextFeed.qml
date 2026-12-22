import QtQuick 2.6
import QtQml 2.2
import com.jolla.lipstick 0.1
import Nemo.Configuration 1.0
import Nemo.DBus 2.0

// The notifications that came since the phone was last open, from the home
// screen's own list. Opening the phone also turns off the notification light, so
// the two agree. Nothing is removed from the list itself.
Item {
    id: feed
    property int texts
    property bool isText          // the newest is a text message
    property string sender
    property string message

    // One notification, as it is now: a new message in it makes it unseen again.
    function mark(note) { return note.id + ":" + note.timestamp.getTime() + ":" + note.itemCount }

    function markAllSeen() {
        var all = []
        for (var i = 0; i < notes.count; ++i) {
            var entry = notes.objectAt(i)
            if (entry && entry.note)
                all.push(mark(entry.note))
        }
        seen.value = all.join(" ")
        refresh()
    }

    function refresh() {
        var n = 0, newest = null, old = String(seen.value).split(" ")
        for (var i = 0; i < notes.count; ++i) {
            var entry = notes.objectAt(i)
            var note = entry ? entry.note : null
            // Not passing previews, nor ones that can't be cleared (USB connected
            // and such), which would never leave the screen.
            if (!note || note.isTransient || /\.preview$/.test(note.category) || !note.userRemovable
                    || old.indexOf(mark(note)) >= 0)
                continue
            n += Math.max(1, note.itemCount || 1)
            if (!newest || note.timestamp > newest.timestamp)
                newest = note
        }
        isText = !!newest && /^x-nemo\.messaging\./.test(newest.category)
        var title = newest ? newest.summary || "" : "", body = newest ? newest.body || "" : ""
        // A text is headed by its sender, anything else by its app.
        var app = newest && !isText ? newest.appName || "" : ""
        sender = app || title || "New"
        message = app && title && title !== app ? title + (body ? ": " + body : "") : body
        texts = n
    }

    // Kept in dconf so that a restart doesn't bring old ones back.
    ConfigurationValue { id: seen; key: "/apps/callbackapps/frontscreen/seen"; defaultValue: "" }

    // On closing too: whatever came while the phone was open has been seen.
    DBusInterface {
        bus: DBus.SystemBus
        service: "com.nokia.mce"
        path: "/com/nokia/mce/signal"
        iface: "com.nokia.mce.signal"
        signalsEnabled: true
        function lid_sensor_filtered_state_ind(state) { feed.markAllSeen() }
    }

    JollaNotificationListModel {
        id: list
        filters: [ { "property": "category", "comparator": "!match", "value": "^x-nemo.system-update" } ]
    }

    Instantiator {
        id: notes
        model: list
        delegate: QtObject {
            readonly property QtObject note: modelData
            readonly property string stamp: note ? note.summary + note.body + note.timestamp + note.itemCount : ""
            onStampChanged: later.restart()
        }
        onObjectAdded: later.restart()
        onObjectRemoved: later.restart()
    }

    Timer { id: later; interval: 50; onTriggered: feed.refresh() }
}
