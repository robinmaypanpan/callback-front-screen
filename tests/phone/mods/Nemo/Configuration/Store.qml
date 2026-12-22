pragma Singleton
import QtQuick 2.6
QtObject { property var all: ({}); function put(k, v) { var o = {}; for (var a in all) o[a] = all[a]; o[k] = v; all = o } }
