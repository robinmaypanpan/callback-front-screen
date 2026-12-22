import QtQuick 2.6
QtObject { property string key; property var defaultValue; property var value: Store.all[key] === undefined ? defaultValue : Store.all[key] }
