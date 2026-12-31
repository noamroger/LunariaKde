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
    readonly property bool busy: running !== "" && running !== "status"
    property string running: ""          // the key being changed
    property bool restartNeeded: false   // the bar must restart to show a change
    property string error: ""
    property string latestVersion: ""    // "" not asked, "?" no answer
    property bool partsChanged: false
    // the update or installation running in a terminal, or how the last one went
    property var job: ({ job: "", state: "", version: "" })
    readonly property bool working: job.state === "running"

    property var queue: []
    property int count: 0
    property string current: ""          // the command that runs
    property P5Support.DataSource shell: P5Support.DataSource {
        engine: "executable"
        onNewData: (command, data) => {
            disconnectSource(command);
            // the engine sometimes gives an answer twice
            if (command !== backend.current) return;
            backend.current = "";
            const task = backend.queue.shift();
            backend.running = "";
            task.done(data["exit code"], String(data["stdout"]).trim(), String(data["stderr"]).trim());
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
        current = quote(Place.home + "/settings/lunaria-settings.sh") + " "
            + queue[0].args.map(quote).join(" ") + " # " + (++count);
        shell.connectSource(current);
    }

    function load() {
        call("load", ["get"], (code, out) => {
            try {
                state = JSON.parse(out);
                ready = true;
                // what the daily check of the bar found
                if (latestVersion === "") latestVersion = state.newVersion || "";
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
            if (code !== 0) error = reason(code, key);
            if (/(^|\n)restart$/.test(out)) restartNeeded = true;
            // what the user did meanwhile is newer than what we would read
            if (queue.length === 0) load();
        });
    }
    // the exit codes of lunaria-settings.sh ("fail_as")
    function reason(code, key) {
        switch (code) {
        case 10: return i18n("The automatic mode needs Plasma 6.5 or newer.");
        case 11: return i18n("Plasma did not answer. Try again in a moment.");
        case 12: return i18n("The window that asks for your password (pkexec) is not installed.");
        case 13: return i18n("No terminal was found. Install Konsole, then try again.");
        case 14: return i18n("System Settings is not installed.");
        }
        if (key === "login") return i18n("The login screen was not changed.");
        return i18n("This could not be changed.");
    }
    function pick(what, title) { change(what, ["pick", what, title]); }
    function login() { change("login", ["login"]); }
    function openPage(page) { change("open", ["open", page]); }
    function restart() {
        call("restart", ["restart"], () => { restartNeeded = false; load(); });
    }
    function checkUpdate() {
        call("latest", ["latest"], (code, out) => latestVersion = out || "?");
    }
    // opens a terminal, and follows what happens in it
    function terminal(what) {
        error = "";
        call(what, [what], code => {
            if (code !== 0) error = reason(code, what);
            readJob();
        });
    }
    function readJob() {
        call("status", ["status"], (code, out) => {
            const before = job.state;
            try { job = JSON.parse(out); } catch (e) { return; }
            if (before === "running" && job.state !== "running") {
                latestVersion = "";
                if (job.state === "ok") partsChanged = false;
                load();
            }
        });
    }
    function dismissJob() { call("dismiss", ["dismiss"], () => job = { job: "", state: "", version: "" }); }
    property Timer follow: Timer {
        interval: 1500
        repeat: true
        running: backend.working
        onTriggered: if (backend.queue.length === 0) backend.readJob()
    }
    Component.onCompleted: { load(); readJob(); }
}
