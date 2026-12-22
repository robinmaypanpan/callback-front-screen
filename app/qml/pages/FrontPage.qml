// Front Screen: the outer display's style and animations. Up and down pick a
// row; left, right and OK change it in the previews only. Save (right soft
// key) puts it on the real front screen; leaving without it changes nothing.
// The previews are the front screen's own designs (copied in by build.sh),
// and saving points the phone at this app's copy of them. "commodore" is the
// phone's original screen, which isn't ours to include, so it has no preview.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../lib/keys.js" as KeyMap
import "../Strings.js" as Str

Page {
    id: page
    property int row: 0
    readonly property var conf: settings.item
    // What the previews show, and what the front screen has now.
    property var draft: ({ style: "blue", calls: "loading", cursor: "on", stripes: "still" })
    property var saved: draft
    readonly property string ours: String(Qt.resolvedUrl("../screens/AuxDisplay.qml")).replace(/^file:\/\//, "")
    readonly property string original: "/usr/share/feature-commodore/auxdisplay/AuxDisplay.qml"
    readonly property bool isOurs: draft.style !== "commodore"
    // Also when the designs are showing from somewhere else, such as a copy in the home folder.
    readonly property bool dirty: !!conf && (JSON.stringify(draft) !== JSON.stringify(saved) || (isOurs && conf.view !== ours))
    readonly property string look: draft.style
    readonly property bool hasCursor: isOurs && look !== "badge"
    readonly property bool hasStripes: look === "badge" || look === "blue"
    readonly property var rows: {
        var out = [
            { key: "style", name: Str.S.frontStyle, values: ["badge", "blue", "ready", "directory", "commodore"],
              labels: [Str.S.frontStyleBadge, Str.S.frontStyleBlue, Str.S.frontStyleReady, Str.S.frontStyleDirectory, Str.S.frontStyleOriginal] }
        ]
        if (isOurs) out.push({ key: "calls", name: Str.S.frontCalls, values: ["loading", "rolling", "still"],
              labels: [Str.S.frontCallsLoading, Str.S.frontCallsRolling, Str.S.frontCallsStill] })
        if (hasStripes) out.push({ key: "stripes", name: Str.S.frontStripes, values: ["still", "moving"], labels: [Str.S.frontStripesStill, Str.S.frontStripesMoving] })
        if (hasCursor) out.push({ key: "cursor", name: Str.S.frontCursor, values: ["on", "off"], labels: [Str.S.frontCursorOn, Str.S.frontCursorOff] })
        return out
    }
    readonly property bool onCalls: rows[row] ? rows[row].key === "calls" : false

    function read() {
        var installed = /\/(harbour-frontscreen|callbackapps-front)\//.test(conf.view)
        saved = { style: installed ? conf.style || "blue" : "commodore", calls: conf.calls, cursor: conf.cursor, stripes: conf.stripes }
        draft = saved
    }
    function save() {
        if (!dirty) return
        for (var k in draft)
            if (draft[k] !== saved[k] && !(k === "style" && !isOurs)) conf[k] = draft[k]
        conf.view = isOurs ? ours : original
        saved = draft
    }
    function current(r) { return draft[r.key] }
    function change(i, by) {
        var r = rows[i]
        if (!conf || !r) return
        row = i
        var n = r.values.length
        var next = {}
        for (var k in draft) next[k] = draft[k]
        next[r.key] = r.values[(Math.max(0, r.values.indexOf(current(r))) + by + n) % n]
        draft = next
    }

    SoftKeys.center: SoftKeyAction { text: Str.S.softChange; onTriggered: page.change(page.row, 1) }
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
            else if (event.key === Qt.Key_Right || KeyMap.actionFor(event.key) === "activate") page.change(page.row, 1)
            else return
            event.accepted = true
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge
        Column {
            id: column
            width: parent.width
            PageHeader { title: Str.S.appName }

            Row {
                id: previews
                visible: page.isOurs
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
                                source: !page.isOurs ? "" : "../screens/Style" + page.look.charAt(0).toUpperCase() + page.look.slice(1) + ".qml"
                                onLoaded: {
                                    item.time = "9:12"; item.ampm = "AM"
                                    if (index === 1) { item.texts = 1; item.sender = Str.S.frontSampleName; item.message = Str.S.frontSampleText }
                                    item.lit = Qt.binding(function () { return page.status === PageStatus.Active && Qt.application.active })
                                    item.blink = Qt.binding(function () { return page.draft.cursor === "on" })
                                    item.flow = Qt.binding(function () { return page.draft.stripes === "moving" })
                                }
                            }
                            Loader {
                                active: index === 1 && page.onCalls && !!design.item
                                source: "../screens/Call.qml"
                                onLoaded: {
                                    item.callerName = Str.S.frontSampleName; item.callerNumber = Str.S.frontSampleNumber
                                    item.stripes = design.item.stripes
                                    item.soft = design.item.lightBlue
                                    item.back = page.look === "badge" ? "black" : design.item.screenBlue
                                    item.mode = Qt.binding(function () { return page.draft.calls })
                                    item.running = Qt.binding(function () { return page.status === PageStatus.Active && Qt.application.active })
                                }
                            }
                        }
                    }
                }
            }
            Label {
                visible: !page.isOurs
                x: Theme.horizontalPageMargin; width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
                color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall
                text: Str.S.frontNoPreview
            }
            Item { width: 1; height: Theme.paddingLarge }

            Label {
                visible: settings.status === Loader.Error
                x: Theme.horizontalPageMargin; width: parent.width - 2 * x
                wrapMode: Text.Wrap; color: Theme.errorColor
                text: Str.S.frontUnavailable
            }
            Repeater {
                model: settings.status === Loader.Ready ? page.rows.length : 0
                BackgroundItem {
                    readonly property var r: page.rows[index] || page.rows[0]
                    width: column.width; height: Theme.itemSizeExtraSmall
                    highlighted: down || page.row === index
                    onClicked: page.change(index, 1)
                    Label {
                        id: name
                        x: Theme.horizontalPageMargin
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: Theme.fontSizeSmall
                        color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
                        text: r.name
                    }
                    Label {
                        anchors { left: name.right; leftMargin: Theme.paddingMedium; right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignRight; truncationMode: TruncationMode.Fade
                        font.pixelSize: Theme.fontSizeSmall
                        color: parent.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                        text: "‹ " + r.labels[Math.max(0, r.values.indexOf(page.current(r)))] + " ›"
                    }
                }
            }
        }
    }
}
