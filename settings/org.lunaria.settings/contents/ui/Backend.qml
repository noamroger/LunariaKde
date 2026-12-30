// Reads and writes the settings with settings/lunaria-settings.sh, one command
// after the other.
import QtQuick
import org.kde.plasma.plasma5support as P5Support
import "place.js" as Place

QtObject {
    id: backend

    property var state: ({ parts: {}, live: {} })
    property bool ready: false
    property bool failed: false
    readonly property bool busy: running !== ""
    property string running: ""          // the key being changed
    property bool restartNeeded: false   // the bar must restart to show a change
    property string error: ""
    property string latestVersion: ""    // "" not asked, "?" no answer
    property bool partsChanged: false

    property var queue: []
    property int count: 0
    property P5Support.DataSource shell: P5Support.DataSource {
        engine: "executable"
        onNewData: (command, data) => {
            disconnectSource(command);
            const job = backend.queue.shift();
            backend.running = "";
            job.done(data["exit code"], String(data["stdout"]).trim(), String(data["stderr"]).trim());
            backend.next();
        }
    }
    function quote(text) { return "'" + String(text).replace(/'/g, "'\\''") + "'"; }
    function call(key, args, done) {
        queue.push({ key: key, args: args, done: done });
        if (queue.length === 1) next();
    }
    function next() {
        if (queue.length === 0) return;
        running = queue[0].key;
        // the number makes each command a new source
        shell.connectSource(quote(Place.home + "/settings/lunaria-settings.sh") + " "
            + queue[0].args.map(quote).join(" ") + " # " + (++count));
    }

    function load() {
        call("load", ["get"], (code, out) => {
            try {
                state = JSON.parse(out);
                ready = true;
            } catch (e) {
                failed = !ready;
            }
        });
    }
    // optimistic: the window shows the choice at once, then what was applied
    function set(key, value, field) {
        if (field) {
            const copy = Object.assign({}, state);
            copy[field] = value;
            state = copy;
        }
        change(key, ["set", key, value]);
    }
    function setLive(key, value, field) {
        const copy = Object.assign({}, state);
        copy.live = Object.assign({}, state.live);
        copy.live[field] = value;
        state = copy;
        change(key, ["set", key, value]);
    }
    function setPart(name, on) {
        const copy = Object.assign({}, state);
        copy.parts = Object.assign({}, state.parts);
        copy.parts[name] = on;
        state = copy;
        partsChanged = true;
        change("part", ["set", "part:" + name, on]);
    }
    function change(key, args) {
        error = "";
        call(key, args, (code, out, err) => {
            if (code !== 0) error = err.split("\n").pop() || i18n("This could not be changed.");
            if (/(^|\n)restart$/.test(out)) restartNeeded = true;
            // what the user did meanwhile is newer than what we would read
            if (queue.length === 0) load();
        });
    }
    function pick(what) { change(what, ["pick", what]); }
    function login() { change("login", ["login"]); }
    function restart() {
        call("restart", ["restart"], () => { restartNeeded = false; load(); });
    }
    function checkUpdate() {
        call("latest", ["latest"], (code, out) => latestVersion = out || "?");
    }
    // opens a terminal, which stays open: nothing waits for it
    function terminal(what) {
        shell.connectSource("setsid -f " + quote(Place.home + "/settings/lunaria-settings.sh") + " " + what + " >/dev/null 2>&1; : " + (++count));
    }
    Component.onCompleted: load()
}
