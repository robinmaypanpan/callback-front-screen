import QtQuick 2.6
import Amber.Mpris 1.0

// What the phone is playing, from any app that tells the home screen (Android
// ones too). Kept for a minute after a pause.
Item {
    id: player
    property bool awake
    readonly property var meta: controller.metaData
    readonly property bool going: controller.playbackStatus === Mpris.Playing
    readonly property bool active: (going || hold.running) && title !== ""
    readonly property string title: words(meta ? meta.title : "")
    readonly property string artist: words(meta ? meta.contributingArtist || meta.albumArtist || meta.albumTitle : "")
    // Only what is on the phone already: nothing is fetched.
    readonly property string cover: {
        var url = String(meta && meta.artUrl || "")
        return /^\//.test(url) ? "file://" + url : /^file:/.test(url) ? url : ""
    }
    readonly property int length: seconds(meta ? meta.duration : 0)
    property int elapsed

    function words(v) { return v === undefined || v === null ? "" : v.join ? v.join(", ") : String(v) }
    // Milliseconds, or microseconds from some players: no track is 11 hours long.
    function seconds(v) { v = Number(v) || 0; return Math.round(v > 4e7 ? v / 1e6 : v / 1e3) }
    function look() { var v = Number(controller.position) || 0; elapsed = Math.round(Number(meta && meta.duration) > 4e7 ? v / 1e6 : v / 1e3) }

    onGoingChanged: { look(); if (going) hold.stop(); else hold.restart() }
    onTitleChanged: look()
    MprisController { id: controller }
    Timer { id: hold; interval: 60000 }
    Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: player.awake && player.going; onTriggered: player.look() }
}
