import QtQuick 2.6

// A window with a striped title bar and a hard shadow.
Item {
    id: win
    property string title
    default property alias inside: content.children
    Rectangle { x: 3; y: 3; width: win.width; height: win.height; color: "black" }
    Rectangle { width: win.width; height: win.height; color: "white"; border.color: "black" }
    Repeater { model: 5; Rectangle { x: 2; y: 2 + index * 2; width: win.width - 4; height: 1; color: "black" } }
    Rectangle { y: 12; width: win.width; height: 1; color: "black" }
    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 1; width: name.width + 6; height: 11; color: "white" }
    DotText { id: name; anchors.horizontalCenter: parent.horizontalCenter; y: 3; color: "black"; text: win.title }
    Item { id: content; y: 13; width: win.width; height: win.height - 13 }
}
