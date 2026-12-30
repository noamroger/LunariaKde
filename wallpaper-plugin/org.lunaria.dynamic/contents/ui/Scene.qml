/* One or two pictures: "above" over "below", with the opacity "mix". */
import QtQuick

Item {
    id: scene
    property url below
    property url above
    property real mix: 0
    property size pixels
    readonly property bool ready: a.status !== Image.Loading && b.status !== Image.Loading

    component Picture: Image {
        anchors.fill: parent
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectCrop
        sourceSize: scene.pixels
    }
    Picture { id: a; source: scene.below }
    Picture { id: b; source: scene.above; opacity: scene.mix; visible: opacity > 0 }
}
