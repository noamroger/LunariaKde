/* Lunaria Dynamic: the wallpaper follows the sun, from day to evening to night.
 * It looks at the time twice a minute and draws nothing in between. */
import QtQuick
import org.kde.plasma.plasmoid
import "lunaria"
import "sun.js" as Sun
import "place.js" as Place
import "sets.js" as Sets

WallpaperItem {
    id: root

    readonly property var conf: root.configuration
    readonly property bool dark: conf.Version === "auto" ? palette.window.hslLightness < 0.5 : conf.Version === "dark"
    property var now: ({ from: "day", to: "day", mix: 0 })
    property Item scene: null      // the one on the screen
    property Item next: null       // the one that loads, then fades in over it

    // Plasma keeps the loading screen until the first picture is there
    loading: scene === null && next !== null && !next.ready

    SystemPalette { id: palette }

    function url(moment) { return Qt.resolvedUrl(Sets.picture(conf.Set, moment, dark)); }

    function update() {
        if (width <= 0 || height <= 0)
            return;
        now = conf.Moment === "auto"
            ? Sun.current(new Date(), Place, conf.FixedHours ? { sunrise: conf.Sunrise, sunset: conf.Sunset } : null)
            : { from: conf.Moment, to: conf.Moment, mix: 0 };
        const below = url(now.from), above = now.to === now.from ? "" : url(now.to);
        const pixels = Qt.size(Math.round(width * Screen.devicePixelRatio), Math.round(height * Screen.devicePixelRatio));
        const last = next || scene;
        if (last && String(last.below) === String(below) && String(last.above) === String(above)
                && last.pixels.width === pixels.width && last.pixels.height === pixels.height && Math.abs(last.mix - now.mix) < 0.1) {
            last.mix = now.mix;     // too small a step to be seen
            return;
        }
        // another picture, or a jump in time (the computer was asleep)
        if (next)
            next.destroy();
        next = sceneComponent.createObject(stage, { below: below, above: above, mix: now.mix, pixels: pixels, opacity: 0 });
        reveal();
    }

    function reveal() {
        if (!next || !next.ready)
            return;
        const old = scene;
        scene = next;
        next = null;
        fade.stop();
        for (const child of [...stage.children])
            if (child !== scene && child !== old)
                child.destroy();
        if (old) {
            old.opacity = 1;
            fade.old = old;
            fade.start();
        } else {
            scene.opacity = 1;
        }
    }

    Rectangle { anchors.fill: parent; color: root.dark ? "#050B18" : "#DCEAFB" }

    Item { id: stage; anchors.fill: parent }

    Component {
        id: sceneComponent
        Scene {
            anchors.fill: parent
            onReadyChanged: if (this === root.next) root.reveal()
        }
    }

    NumberAnimation {
        id: fade
        property Item old: null
        target: root.scene
        property: "opacity"
        from: 0; to: 1
        duration: Theme.durationScene
        easing.type: Easing.OutCubic
        onFinished: if (old) { old.destroy(); old = null; }
    }

    // rounded screen, as on the LunariaOS captures
    Repeater {
        model: root.conf.RoundCorners ? 4 : 0
        Canvas {
            required property int index
            width: root.conf.CornerRadius
            height: width
            x: index % 2 ? root.width - width : 0
            y: index > 1 ? root.height - height : 0
            rotation: [0, 90, 270, 180][index]
            onWidthChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.fillStyle = "#000000";
                c.beginPath();
                c.moveTo(0, 0);
                c.lineTo(width, 0);
                c.arc(width, height, width, -Math.PI / 2, Math.PI, true);
                c.closePath();
                c.fill();
            }
        }
    }

    Timer { interval: 30000; repeat: true; running: true; onTriggered: root.update() }
    // several properties change together (screen size, settings): one update
    Timer { id: soon; interval: 50; onTriggered: root.update() }
    onWidthChanged: soon.restart()
    onHeightChanged: soon.restart()
    onDarkChanged: soon.restart()
    Connections {
        target: root.configuration
        function onValueChanged() { soon.restart(); }
    }
    Component.onCompleted: update()
}
