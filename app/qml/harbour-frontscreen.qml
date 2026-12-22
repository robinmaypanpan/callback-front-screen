import QtQuick 2.0
import Sailfish.Silica 1.0
import "Strings.js" as Str

ApplicationWindow {
    initialPage: Qt.resolvedUrl("pages/FrontPage.qml")
    cover: Component {
        CoverBackground { Label { anchors.centerIn: parent; text: Str.S.appName } }
    }
    allowedOrientations: defaultAllowedOrientations
}
