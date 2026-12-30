// The timer. One object for the whole desktop (Plasma's widgets share a QML
// engine), so it runs with every panel closed, and the clock and the pill of
// the Activity Bar show the same one. It is written to
// ~/.config/lunaria-clock.conf: a timer survives a restart of Plasma, and one
// that ended meanwhile is announced when Plasma is back.
pragma Singleton
import QtQuick
import QtCore
import "../format.js" as Format

Item {
    id: store

    property string phase: "idle"          // idle, running, paused, done
    property int duration: 5 * 60000        // the length chosen, in ms
    property double end: 0                  // when a running timer rings
    property int remaining: duration        // in ms, updated every second
    readonly property bool active: phase !== "idle"
    readonly property string text: Format.countdown(remaining)

    function setDuration(ms) {
        if (active) return;
        duration = Math.max(60000, Math.min(24 * 3600000 - 60000, ms));
        remaining = duration;
        save();
    }
    function start() {
        remaining = duration;
        resume();
    }
    function resume() {
        dismiss();
        end = Date.now() + remaining;
        phase = "running";
        tick();
        save();
    }
    function pause() {
        if (phase !== "running") return;
        remaining = Math.max(0, end - Date.now());
        phase = "paused";
        save();
    }
    function add(ms) {
        if (phase === "done") remaining = 0;
        if (phase === "running") {
            end += ms;
            tick();
        } else {
            remaining += ms;
        }
        if (phase === "done") resume();
        save();
    }
    function stop() {
        dismiss();
        phase = "idle";
        remaining = duration;
        save();
    }

    function tick() {
        remaining = Math.max(0, end - Date.now());
        if (remaining === 0) {
            finish();
        } else {
            // just after the next change of the displayed second
            ticker.interval = (remaining % 1000 || 1000) + 10;
            ticker.restart();
        }
    }
    Timer { id: ticker; onTriggered: if (store.phase === "running") store.tick() }

    function finish() {
        phase = "done";
        save();
        announce();
    }
    // no i18n() here: a singleton is outside the context of the widgets. They
    // give the words (TimerWords.qml), maybe after a timer that ended while
    // Plasma was away: it is announced then.
    property var words: null
    property bool announced: true
    onWordsChanged: if (!announced) announce()
    function announce() {
        announced = words !== null;
        if (!announced || !notification.item) return;
        const late = Date.now() - end > 60000;
        const time = Qt.formatTime(new Date(end), Qt.locale().timeFormat(Locale.ShortFormat));
        notification.item.send(words.title, (late ? words.endedAt : words.ended)
            .replace("%1", Format.duration(duration)).replace("%2", time));
    }
    // the pill says "0:00" for a minute, or until it is clicked
    Timer {
        interval: 60000
        running: store.phase === "done"
        onTriggered: {
            store.phase = "idle";
            store.stop();
        }
    }
    function dismiss() {
        announced = true;
        if (phase === "done" && notification.item) notification.item.dismiss();
    }
    Loader {
        id: notification
        source: "TimerNotification.qml"
        onStatusChanged: if (status === Loader.Error && source.toString().endsWith("TimerNotification.qml")) {
            source = "TimerNotifySend.qml";
        }
    }

    // ---------------------------------------------------- open the clock
    // The pill opens the panel of the clock on its own screen.
    property var clocks: []
    function addClock(clock) { clocks = clocks.concat([clock]); }
    function removeClock(clock) { clocks = clocks.filter((c) => c !== clock); }
    function toggleClock(screen) {
        const clock = clocks.find((c) => c.screenName === screen) || clocks[0];
        if (clock) clock.expanded = !clock.expanded;
    }

    // ------------------------------------------------------------- saved
    Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/lunaria-clock.conf"
        category: "Timer"
        property string state: "idle"
        property int duration: 5 * 60000
        property double end: 0
        property int remaining: 0
    }
    function save() {
        saved.state = phase;
        saved.duration = duration;
        saved.end = end;
        saved.remaining = remaining;
        saved.sync();
    }
    Component.onCompleted: {
        duration = saved.duration;
        end = saved.end;
        remaining = duration;
        if (saved.state === "running") {
            phase = "running";
            tick();
        } else if (saved.state === "paused") {
            remaining = saved.remaining;
            phase = "paused";
        }
    }
}
