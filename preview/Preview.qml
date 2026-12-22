import QtQuick 2.6
import "../screen"

// Draws every panel in every state and saves each as a picture.
Item {
    id: root
    width: 128; height: 160
    readonly property var none: ({ time: "9:12", ampm: "AM" })
    readonly property var one: ({ time: "9:12", ampm: "AM", texts: 1, sender: "Alex", message: "Running late, be there about 7. Want me to bring anything?" })
    readonly property var shots: [
        ["StyleBlue", "clock", none], ["StyleBlue", "text", one],
        ["StyleBadge", "clock", none], ["StyleBadge", "text", one],
        ["StyleReady", "clock", none], ["StyleReady", "text", one],
        ["StyleDirectory", "clock", none], ["StyleDirectory", "text", one],
        ["StyleBlue", "wide", { time: "12:48", ampm: "PM", texts: 3, sender: "Sam Rivera", message: "OK so the good news is the parts came in early. The bad news is they sent two left ones, so I have to go back on Thursday" }],
        ["StyleBadge", "wide", { time: "12:48", ampm: "PM", battery: 100, texts: 15, sender: "Sam Rivera-Jones", message: "The parts came in early." }],
        ["Call", "call", { callerName: "Alex", callerNumber: "555 0142", back: "black", soft: "#7c78f0", stripes: ["#eb0000", "#ff6800", "#f5c000", "#00c000", "#00a0fb"] }]
    ]
    property int n
    Loader { id: loader; anchors.fill: parent }
    function next() {
        if (n >= shots.length) { Qt.quit(); return }
        loader.setSource("../screen/" + shots[n][0] + ".qml", shots[n][2])
        settle.start()
    }
    Timer {
        id: settle; interval: 300
        onTriggered: loader.item.grabToImage(function(r) {
            console.log(shots[n][0], shots[n][1], r.saveToFile("/out/" + shots[n][0] + "-" + shots[n][1] + ".png"))
            ++n; next()
        })
    }
    Component.onCompleted: next()
}
