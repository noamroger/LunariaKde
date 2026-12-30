/*
 * Keeps the wallpaper chosen for the lock screen.
 *
 * Plasma's image wallpaper loads the picture again when its window gets its
 * final size. If that happens while the first picture is being shown, it takes
 * the picture for a broken file and shows the wallpaper of the desktop theme
 * instead (seen in Plasma 6.6: Lunaria Arc instead of Arc Night). This puts the
 * right one back, before the wrong one is drawn.
 */
import QtQuick

Item {
    id: guard
    property Item picture: null
    property Item view: null            // the part that loads the picture
    property int attempts: 5            // a picture that really is missing stays replaced

    function find() {
        if (!picture || picture.pluginName !== "org.kde.image") {
            return;
        }
        for (const child of picture.children) {
            if (child.source !== undefined && child.modelImage !== undefined) {
                view = child;
                restore();
                return;
            }
        }
    }
    function plain(url) { return String(url).replace(/^file:\/\//, "").replace(/\/$/, ""); }
    function restore() {
        const wanted = picture && picture.configuration ? picture.configuration.Image : "";
        if (view && wanted && attempts > 0 && plain(view.source) !== plain(wanted)) {
            attempts--;
            view.source = wanted;
        }
    }
    onPictureChanged: find()
    Component.onCompleted: find()
    Connections {
        target: guard.view
        ignoreUnknownSignals: true
        function onSourceChanged() { Qt.callLater(guard.restore); }
    }
}
