import QtQuick 2.0
QtObject { property string key; property var defaultValue; property var value: /style$/.test(key) ? "tape" : /aux_display/.test(key) ? "/usr/share/harbour-frontscreen/qml/v/AuxDisplay.qml" : defaultValue }
