import QtQuick 2.6
Item {
    id: t
    property var c
    function check(name, got, want) { console.warn(JSON.stringify(got) === JSON.stringify(want) ? "ok" : "NOT OK", name, JSON.stringify(got)) }
    Loader { id: l; source: "file:///q/Player.qml" }
    Component.onCompleted: {
        var p = l.item
        for (var i = 0; i < p.resources.length; ++i) if (p.resources[i].metaData !== undefined) c = p.resources[i]
        check("nothing playing", p.active, false)
        c.metaData = { title: "Song", contributingArtist: ["A", "B"], artUrl: "file:///c.jpg", duration: 232000 }
        c.position = 98000; c.playbackStatus = 1
        check("playing", [p.active, p.title, p.artist, p.cover, p.length, p.elapsed], [true, "Song", "A, B", "file:///c.jpg", 232, 98])
        c.playbackStatus = 2
        check("just paused", p.active, true)
        c.metaData = { title: "Two", albumArtist: "C", artUrl: "https://example.com/c.jpg", duration: 45000000 }
        c.position = 98000; c.playbackStatus = 1
        check("over 12 hours, web cover left alone", [p.title, p.artist, p.cover, p.length, p.elapsed], ["Two", "C", "", 45000, 98])
        c.currentService = "org.mpris.MediaPlayer2.jolla-mediaplayer.instance1"
        c.metaData = { title: "Own", duration: 183 }
        check("the Media app's short lengths", p.length, 183)
        c.metaData = { title: "Three", artUrl: "/data/c.jpg" }
        check("plain path, no length", [p.artist, p.cover, p.length], ["", "file:///data/c.jpg", 0])
        c.metaData = undefined
        check("no details", p.active, false)
        Qt.quit()
    }
    Timer { interval: 3000; running: true; onTriggered: Qt.quit() }
}
