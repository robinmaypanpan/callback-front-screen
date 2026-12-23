// Front Screen: the outer display's style and animations. Up and down pick a
// row; left and right change it in the previews only, and OK does nothing. Save (right soft
// key) puts it on the real front screen; leaving without it changes nothing.
// The previews are the front screen's own designs (copied in by build.sh),
// and saving points the phone at this app's copy of them, in a folder named
// after the version (see the spec). "commodore" is the
// phone's original screen: not ours to include, so its previews load it from the
// phone (harbour-frontscreen.profile lets the app read it) and show it as it is now.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../lib/version.js" as Version
import "../screens/when.js" as When
import "../Strings.js" as Str

Page {
    id: page
    property int row: 0
    readonly property var conf: settings.item
    // What the previews show, and what the front screen has now.
    property var draft: ({ style: "blue", calls: "loading", maze: "moving", tint: "c64", edge: 0, music: "on", messages: "full", charging: "on", alarms: "on", zero: "hide", date: "day",
                           stripes_badge: "still", stripes_blue: "still", stripes_raster: "still", cursor_blue: "on", cursor_ready: "on", cursor_directory: "on", cursor_adventure: "on", cursor_scores: "on" })
    property var saved: draft
    readonly property string ours: String(Qt.resolvedUrl("../v" + Version.V + "/AuxDisplay.qml")).replace(/^file:\/\//, "")
    readonly property string original: "/usr/share/feature-commodore/auxdisplay/AuxDisplay.qml"
    readonly property bool isOurs: draft.style !== "commodore"
    // Also when the phone shows another file than the one chosen: a copy of the designs in the
    // home folder, or another app's front screen, which Default then replaces with the original.
    readonly property bool dirty: !!conf && (JSON.stringify(draft) !== JSON.stringify(saved) || conf.view !== (isOurs ? ours : original))
    readonly property string look: draft.style
    readonly property bool hasCursor: ["blue", "ready", "directory", "adventure", "scores"].indexOf(look) >= 0
    readonly property bool hasStripes: ["badge", "blue", "raster"].indexOf(look) >= 0
    readonly property var drawn: ["hills", "board", "disc", "edges", "camcorder", "air", "sunrise", "train", "rings"]
    // Styles with a call screen of their own; the others share the tape's bars.
    readonly property bool ownCalls: ["raster", "maze", "adventure", "scores", "desktop"].concat(drawn).indexOf(look) >= 0
    // The styles come in collections, the phone's own screen in one by itself; the one shown is the current style's.
    readonly property var collections: ({
        c8020: ["badge", "edges", "board"],
        c64: ["blue", "raster", "maze", "ready", "directory", "adventure", "scores", "desktop"],
        y2k: ["hills", "disc", "camcorder", "air", "sunrise", "train", "rings"],
        original: ["commodore"]
    })
    readonly property var styleNames: ({
        badge: Str.S.frontStyleBadge, edges: Str.S.frontStyleEdges, board: Str.S.frontStyleBoard, commodore: Str.S.frontStyleOriginal,
        blue: Str.S.frontStyleBlue, raster: Str.S.frontStyleRaster, maze: Str.S.frontStyleMaze, ready: Str.S.frontStyleReady, directory: Str.S.frontStyleDirectory,
        adventure: Str.S.frontStyleAdventure, scores: Str.S.frontStyleScores, desktop: Str.S.frontStyleDesktop,
        hills: Str.S.frontStyleHills, disc: Str.S.frontStyleDisc, camcorder: Str.S.frontStyleCamcorder, air: Str.S.frontStyleAir, sunrise: Str.S.frontStyleSunrise, train: Str.S.frontStyleTrain, rings: Str.S.frontStyleRings
    })
    readonly property string collection: { for (var c in collections) if (collections[c].indexOf(look) >= 0) return c; return "c64" }
    // The style last looked at in each collection, to come back to.
    property var visited: ({})
    // sub: indented under the row or heading above it. heading: a title over the row.
    readonly property var rows: {
        var out = [
            { key: "collection", name: Str.S.frontCollection, values: ["c8020", "c64", "y2k", "original"], labels: [Str.S.frontCollection8020, Str.S.frontCollectionC64, Str.S.frontCollectionY2k, Str.S.frontStyleOriginal] }
        ]
        if (isOurs) out.push({ key: "style", name: Str.S.frontStyle, values: collections[collection], labels: collections[collection].map(function (v) { return styleNames[v] }) })
        if (look === "blue") out.push({ sub: true, key: "tint", name: Str.S.frontTint, values: ["c64", "c128", "amber", "ruby", "plum", "vic"],
              labels: [Str.S.frontTintC64, Str.S.frontTintC128, Str.S.frontTintAmber, Str.S.frontTintRuby, Str.S.frontTintPlum, Str.S.frontTintVic] })
        // For lining the stripes up with the printed ones: how many dots down.
        if (look === "edges") out.push({ sub: true, key: "edge", name: Str.S.frontEdge, values: [-8, -7, -6, -5, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8], labels: ["-8", "-7", "-6", "-5", "-4", "-3", "-2", "-1", "0", "+1", "+2", "+3", "+4", "+5", "+6", "+7", "+8"] })
        if (hasStripes) out.push({ sub: true, key: "stripes_" + look, name: Str.S.frontStripes, values: ["still", "moving"], labels: [Str.S.frontStripesStill, Str.S.frontStripesMoving] })
        if (hasCursor) out.push({ sub: true, key: "cursor_" + look, name: look === "scores" ? Str.S.frontCoin : Str.S.frontCursor, values: ["on", "off"], labels: [Str.S.frontCursorOn, Str.S.frontCursorOff] })
        if (isOurs && look === "maze") out.push({ sub: true, key: "maze", name: Str.S.frontMaze, values: ["moving", "still"], labels: [Str.S.frontMazeMoving, Str.S.frontMazeStill] })
        if (isOurs) {
            if (ownCalls) out.push({ heading: Str.S.frontEvents, sub: true, key: "calls", name: Str.S.frontCalls, values: ["loading", "still"], labels: [Str.S.frontStripesMoving, Str.S.frontStripesStill] })
            else out.push({ heading: Str.S.frontEvents, sub: true, key: "calls", name: Str.S.frontCalls, values: ["loading", "rolling", "still"],
                       labels: [Str.S.frontCallsLoading, Str.S.frontCallsRolling, Str.S.frontCallsStill] })
            out.push({ sub: true, key: "alarms", name: Str.S.frontAlarms, values: ["on", "off"], labels: [Str.S.frontAlarmsOn, Str.S.frontAlarmsOff] })
            out.push({ sub: true, key: "music", name: Str.S.frontMusic, values: ["on", "off"], labels: [Str.S.frontMusicOn, Str.S.frontMusicOff] })
            out.push({ sub: true, key: "charging", name: Str.S.frontPower, values: ["on", "off"], labels: [Str.S.frontPowerOn, Str.S.frontPowerOff] })
            out.push({ heading: Str.S.frontGeneral, sub: true, key: "messages", name: Str.S.frontMessages, values: ["full", "sender", "hidden"], labels: [Str.S.frontMessagesFull, Str.S.frontMessagesSender, Str.S.frontMessagesHidden] })
            out.push({ sub: true, key: "date", name: Str.S.frontDate, values: ["day", "month"], labels: [Str.S.frontDateDay, Str.S.frontDateMonth] })
            out.push({ sub: true, key: "zero", name: Str.S.frontZero, values: ["show", "hide"], labels: [Str.S.frontZeroShow, Str.S.frontZeroHide] })
        }
        return out
    }
    readonly property bool onCalls: rows[row] ? rows[row].key === "calls" : false
    readonly property bool onAlarms: rows[row] ? rows[row].key === "alarms" : false
    readonly property bool onPower: rows[row] ? rows[row].key === "charging" : false
    readonly property bool onMusic: rows[row] ? rows[row].key === "music" : false

    // A morning time, so that every choice shows.
    readonly property date sample: new Date(2026, 11, 22, 9, 12)
    readonly property bool twelve: !!conf && conf.phoneHours === "12"

    function read() {
        var installed = /\/(harbour-frontscreen|callbackapps-front)\//.test(conf.view)
        // A style that has since been dropped shows as blue on the front screen.
        var style = styleNames[conf.style] ? conf.style : "blue"
        saved = { style: installed ? style : "commodore", calls: conf.calls, maze: conf.maze, tint: conf.tint, edge: Number(conf.edge) || 0, music: conf.music, messages: conf.messages, charging: conf.charging, alarms: conf.alarms,
                  stripes_badge: conf.stripes_badge, stripes_blue: conf.stripes_blue, stripes_raster: conf.stripes_raster, cursor_blue: conf.cursor_blue, cursor_ready: conf.cursor_ready, cursor_directory: conf.cursor_directory, cursor_adventure: conf.cursor_adventure, cursor_scores: conf.cursor_scores,
                  date: conf.date,
                  zero: conf.zero || (conf.phoneHours === "12" ? "hide" : "show") }
        draft = saved
    }
    function save() {
        if (!dirty) return
        for (var k in draft)
            if (k !== "style" || isOurs) conf[k] = draft[k]
        conf.view = isOurs ? ours : original
        saved = draft
    }
    function current(r) { return r.key === "collection" ? collection : draft[r.key] }
    function change(i, by) {
        var r = rows[i]
        if (!conf || !r) return
        row = i
        var n = r.values.length
        var next = {}
        for (var k in draft) next[k] = draft[k]
        var value = r.values[(Math.max(0, r.values.indexOf(current(r))) + by + n) % n]
        visited[collection] = look
        if (r.key === "collection") next.style = visited[value] || collections[value][0]
        else next[r.key] = value
        draft = next
    }

    SoftKeys.right: SoftKeyAction { text: Str.S.softSave; enabled: page.dirty; onTriggered: page.save() }
    onStatusChanged: if (status === PageStatus.Active) keys.forceActiveFocus()

    Loader { id: settings; source: "Settings.qml"; onLoaded: page.read() }

    Item {
        id: keys
        focus: true
        Keys.onPressed: {
            if (event.key === Qt.Key_S && event.modifiers & Qt.ControlModifier) page.save()
            else if (event.key === Qt.Key_Up) page.row = Math.max(0, page.row - 1)
            else if (event.key === Qt.Key_Down) page.row = Math.min(page.rows.length - 1, page.row + 1)
            else if (event.key === Qt.Key_Left) page.change(page.row, -1)
            else if (event.key === Qt.Key_Right) page.change(page.row, 1)
            else return
            event.accepted = true
        }
    }

    Column {
        id: column
        width: parent.width
        PageHeader { title: Str.S.appName }

        Row {
            id: previews
            // As big as fits, in half steps so that the dots stay even.
            readonly property real zoom: Math.max(1, Math.floor((page.width - 3 * Theme.paddingLarge) / 128) / 2)
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.paddingLarge
            Repeater {
                model: 2
                Item {
                    width: 128 * previews.zoom; height: 160 * previews.zoom
                    Item {
                        width: 128; height: 160
                        scale: previews.zoom; transformOrigin: Item.TopLeft
                        clip: true
                        Loader {
                            id: design
                            // Built afresh on each return to the app: in the background
                            // the drawn lettering is lost, and wouldn't come back.
                            active: Qt.application.active
                            source: !page.isOurs ? "file://" + page.original : "../screens/Style" + page.look.charAt(0).toUpperCase() + page.look.slice(1) + ".qml"
                            onLoaded: {
                                if (!page.isOurs) {
                                    item.lit = Qt.binding(function () { return page.status === PageStatus.Active && Qt.application.active })
                                    if (index === 1) { item.callerName = Str.S.frontSampleName; item.callerNumber = Str.S.frontSampleNumber; item.ringing = true }
                                    return
                                }
                                item.time = Qt.binding(function () { return When.time(page.sample, page.twelve, page.draft.zero) })
                                item.ampm = Qt.binding(function () { return When.ampm(page.sample, page.twelve) })
                                item.date = Qt.binding(function () { return When.day(page.sample, page.draft.date) })
                                item.tint = Qt.binding(function () { return page.draft.tint })
                                item.edge = Qt.binding(function () { return page.draft.edge })
                                item.clock = 9.2
                                item.callerName = Str.S.frontSampleName; item.callerNumber = Str.S.frontSampleNumber
                                item.callMode = Qt.binding(function () { return page.draft.calls })
                                item.callMoves = Qt.binding(function () { return page.draft.calls !== "still" && page.status === PageStatus.Active && Qt.application.active })
                                if (index === 1) {
                                    // The second box shows a message, or audio while that setting is picked.
                                    item.music = Qt.binding(function () { return page.onMusic && page.draft.music === "on" })
                                    item.song = Str.S.frontSampleSong; item.artist = Str.S.frontSampleArtist
                                    item.cover = "sample"; item.length = 232; item.elapsed = 98
                                }
                                if (index === 1) {
                                    item.alarm = Qt.binding(function () { return page.onAlarms && page.draft.alarms === "on" })
                                    item.alarmTitle = Qt.binding(function () { return page.draft.messages === "hidden" ? "" : Str.S.frontSampleAlarm })
                                }
                                if (index === 1) { item.charging = Qt.binding(function () { return page.onPower && page.draft.charging === "on" })
                                    item.texts = Qt.binding(function () { return item.music || item.charging ? 0 : page.look === "scores" ? 3 : 1 }); 
                                    item.sender = Qt.binding(function () { return page.draft.messages === "hidden" ? Str.S.frontSampleHidden : Str.S.frontSampleName })
                                    item.message = Qt.binding(function () { return page.draft.messages === "full" ? Str.S.frontSampleText : "" }) }
                                if (index === 1 && page.look === "scores") {
                                    item.list = Qt.binding(function () {
                                        return [[Str.S.frontSampleName, 12], [Str.S.frontSampleName2, 5], [Str.S.frontSampleName3, 1]].map(function (e) {
                                            return { who: page.draft.messages === "hidden" ? Str.S.frontSampleHidden : e[0], at: When.time(new Date(2026, 11, 22, 9, e[1]), page.twelve, page.draft.zero) }
                                        })
                                    })
                                }
                                item.lit = Qt.binding(function () { return page.status === PageStatus.Active && Qt.application.active })
                                item.blink = Qt.binding(function () { return page.draft["cursor_" + page.look] !== "off" })
                                item.draws = Qt.binding(function () { return page.draft.maze === "moving" })
                                item.flow = Qt.binding(function () { return page.draft["stripes_" + page.look] === "moving" })
                            }
                        }
                        // If it won't load, the boxes stay, so that nothing jumps.
                        Rectangle {
                            visible: !page.isOurs && design.status === Loader.Error
                            anchors.fill: parent; color: "black"; border.color: Theme.secondaryColor
                            Label {
                                anchors.centerIn: parent; width: parent.width - 16
                                horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
                                color: Theme.secondaryColor; font.pixelSize: 12
                                text: index === 0 ? Str.S.frontNoPreview : Str.S.frontNoPreview2
                            }
                        }
                        Loader {
                            anchors.fill: parent
                            sourceComponent: index === 1 && page.onCalls && page.isOurs && design.item && design.item.callScreen ? design.item.callScreen : null
                        }
                        Loader {
                            active: index === 1 && page.onCalls && !!design.item && !design.item.callScreen
                            source: "../screens/Call.qml"
                            onLoaded: {
                                item.callerName = Str.S.frontSampleName; item.callerNumber = Str.S.frontSampleNumber
                                item.stripes = design.item.stripes
                                item.soft = design.item.lightBlue
                                if (page.look === "blue") {
                                    item.ink = Qt.binding(function () { return design.item.ink })
                                    item.accent = Qt.binding(function () { return design.item.accent })
                                }
                                item.back = design.item.color === Qt.rgba(0, 0, 0, 1) ? "black" : design.item.screenBlue
                                item.mode = Qt.binding(function () { return page.draft.calls })
                                item.running = Qt.binding(function () { return page.status === PageStatus.Active && Qt.application.active })
                            }
                        }
                    }
                }
            }
        }
        Item { width: 1; height: Theme.paddingLarge }

        Label {
            visible: settings.status === Loader.Error
            x: Theme.horizontalPageMargin; width: parent.width - 2 * x
            wrapMode: Text.Wrap; color: Theme.errorColor
            text: Str.S.frontUnavailable
        }
    }

    // The previews stay put; the settings scroll under them.
    SilicaFlickable {
        id: flick
        anchors { top: column.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        contentHeight: list.height
        function reveal() {
            var line = lines.itemAt(page.row)
            if (!line) return
            var h = line.height, y = line.y
            contentY = Math.max(0, Math.min(Math.max(Math.min(contentY, y), y + h - height), list.height - height))
        }
        onHeightChanged: reveal()
        Connections { target: page; onRowChanged: flick.reveal() }
        VerticalScrollDecorator {}
        Column {
            id: list
            width: parent.width
            Repeater {
                id: lines
                model: settings.status === Loader.Ready ? page.rows.length : 0
                Item {
                    id: line
                    readonly property var r: page.rows[index] || page.rows[0]
                    width: column.width; height: (r.heading ? title.height : 0) + button.height
                    Label {
                        id: title
                        visible: !!line.r.heading
                        x: Theme.horizontalPageMargin
                        height: Theme.itemSizeExtraSmall; verticalAlignment: Text.AlignVCenter
                        font.pixelSize: Theme.fontSizeSmall; color: Theme.secondaryHighlightColor
                        text: line.r.heading || ""
                    }
                    BackgroundItem {
                        id: button
                        anchors.bottom: parent.bottom
                        width: parent.width; height: Theme.itemSizeExtraSmall
                        highlighted: down || page.row === index
                        onClicked: page.change(index, 1)
                        Label {
                            id: name
                            x: Theme.horizontalPageMargin + (line.r.sub ? Theme.paddingLarge : 0)
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: Theme.fontSizeSmall
                            color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
                            text: line.r.name
                        }
                        Label {
                            anchors { left: name.right; leftMargin: Theme.paddingMedium; right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                            horizontalAlignment: Text.AlignRight; truncationMode: TruncationMode.Fade
                            font.pixelSize: Theme.fontSizeSmall
                            color: parent.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                            text: "‹ " + line.r.labels[Math.max(0, line.r.values.indexOf(page.current(line.r)))] + " ›"
                        }
                    }
                }
            }
            Label {
                visible: !page.isOurs
                x: Theme.horizontalPageMargin; width: parent.width - 2 * x
                height: implicitHeight + Theme.paddingMedium; verticalAlignment: Text.AlignBottom; wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall; color: Theme.secondaryColor
                text: Str.S.frontOriginalAbout
            }
        }
    }
}
