import QtQuick 2.6

Item {
    property int bars
    property color color
    width: 14; height: 8
    Repeater {
        model: 5
        Rectangle { x: index * 3; width: 2; height: 2 + index * 1.5; y: 8 - height; color: parent.color; opacity: index < bars ? 1 : 0.3 }
    }
}
