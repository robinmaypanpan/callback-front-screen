import QtQuick 2.6
// What an app would share. The test reaches it
// through the player's children.
QtObject {
    property int playbackStatus: 0
    property real position: 0
    property var metaData: ({})
}
