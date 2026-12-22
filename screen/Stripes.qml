import QtQuick 2.6

Column {
    id: stripes
    property var colors
    property int shift
    property int thick: 2
    property int gap: 1
    spacing: gap
    Repeater { model: 5; Rectangle { width: stripes.width; height: stripes.thick; color: stripes.colors[(index + stripes.shift) % 5] } }
}
