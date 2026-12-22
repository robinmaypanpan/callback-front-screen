import QtQuick 2.6
Item { Loader { id: l; source: "file:///q/TextFeed.qml"; onStatusChanged: console.warn("status", status) } Timer { interval: 600; running: true; onTriggered: { console.warn("texts", l.item.texts, l.item.sender, "|", l.item.message, "| list", JSON.stringify(l.item.list)); Qt.quit() } } }
