// Runs the KWin effects against a stand-in for KWin's scripting API (CI):
// node tools/check-effects.js
//
// KWin only prints a script error to its log, and the animation is lost. This
// goes through every window event, at each animation speed, with and without
// reduced motion, and checks that:
// - the effects only use what Plasma 6.0 to 6.8 all have (API below, read from
//   the headers of KWin 6.0.5 to 6.8.4);
// - every duration is a design token multiplied by KDE's animation speed;
// - nothing runs at the speed "Instant", nothing moves with reduced motion;
// - the forced blur is taken back once the animation is over.
"use strict";
const fs = require("fs");
const path = require("path");
const vm = require("vm");

const ROOT = path.join(__dirname, "..");
const MOVES = ["Scale", "Size", "Translation", "Position"];
const ATTRIBUTES = ["Opacity", "Brightness", "Saturation", "Scale", "Rotation", "Position", "Size", "Translation",
                    "Clip", "Generic", "CrossFadePrevious", "Shader", "ShaderUniform"];
const WINDOW_FLAGS = ["hasDecoration", "popupWindow", "lockScreen", "outline", "normalWindow", "dialog", "tooltip",
                      "splash", "toolbar", "onScreenDisplay", "notification", "criticalNotification", "utility",
                      "minimized", "move", "resize", "skipsCloseAnimation"];
// missing in Plasma 6.0: reads as undefined there
const NEWER_FLAGS = ["appletPopup"];

let failures = 0, checks = 0, where = "";
function expect(ok, what) {
    checks++;
    if (!ok) {
        failures++;
        console.log(`::error::${where}: ${what}`);
    }
}

// an object that refuses the names KWin does not have
function strict(name, target, extra = () => false) {
    return new Proxy(target, {
        get(t, key) {
            if (key in t || typeof key === "symbol" || extra(key)) {
                return t[key];
            }
            throw new Error(`${name}.${key} does not exist in KWin`);
        }
    });
}
function signal() {
    const slots = [];
    return { connect: f => slots.push(f), emit: (...args) => slots.forEach(f => f(...args)) };
}

class Session {
    constructor(name, { speed = 1, reduced = false, shaders = true, loaded = [] } = {}) {
        this.running = [];
        this.started = [];
        this.nextId = 1;
        this.speed = speed;
        this.windows = [];
        this.grabs = new Map();
        const session = this;
        this.effect = strict("effect", {
            configChanged: signal(), animationEnded: signal(),
            readConfig: (key, fallback) => key === "ReducedMotion" ? reduced : fallback,
            addFragmentShader: () => { if (!shaders) { throw new Error("Shader failed to load"); } return 1; },
            isGrabbed: (w, role) => session.grabs.get(w)?.[role] === "other",
            grab: (w, role) => {
                const held = session.grabs.get(w) ?? {};
                if (held[role]) { return false; }
                held[role] = "me"; session.grabs.set(w, held);
                return true;
            }
        });
        this.effects = strict("effects", {
            windowAdded: signal(), windowClosed: signal(), windowDeleted: signal(), windowDataChanged: signal(),
            stackingOrder: this.windows, hasActiveFullScreenEffect: false, addRepaintFull: () => {}, cursorPos: { x: 100, y: 100 },
            isEffectLoaded: n => loaded.includes(n)
        });
        const Effect = { MapTexture: 1, Modulate: 4, AdjustSaturation: 8, Forward: 0, Backward: 1,
                         WindowAddedGrabRole: 1, WindowClosedGrabRole: 2, WindowForceBlurRole: 5,
                         WindowForceBackgroundContrastRole: 7 };
        ATTRIBUTES.forEach((a, i) => { Effect[a] = i; });
        const context = {
            effect: this.effect, effects: this.effects, Effect: strict("Effect", Effect),
            QEasingCurve: strict("QEasingCurve", { Linear: 0, OutCubic: 6 }),
            animationTime: ms => Math.max(1, Math.trunc(ms * speed)),
            animate: settings => session.animate(settings),
            cancel: ids => session.drop(ids),
            redirect: ids => ids.every(id => session.running.some(a => a.id === id)),
            retarget: ids => ids.every(id => session.running.some(a => a.id === id)),
            print: () => {}
        };
        const file = path.join(ROOT, "kwin-effects", name, "contents/code/main.js");
        this.tokens = Function(fs.readFileSync(file, "utf8").match(/^const DURATION = .*$/m)[0] + "; return DURATION;")();
        vm.runInNewContext(fs.readFileSync(file, "utf8"), context, { filename: name + "/main.js" });
    }
    animate(settings) {
        return settings.animations.map(a => {
            const one = { window: settings.window, duration: settings.duration, curve: settings.curve, ...a };
            expect(Number.isInteger(one.type), "animation without a type");
            expect(one.curve === 6, "a curve other than OutCubic");
            const still = one.duration === 1 && one.from === one.to;     // waits for one frame
            expect(still || Object.values(this.tokens).some(t => Math.max(1, Math.trunc(t * this.speed)) === one.duration),
                   `${one.duration} ms is not a token at speed ${this.speed}`);
            for (const end of [one.from, one.to]) {
                expect(Number.isFinite(end) || (Number.isFinite(end?.value1) && Number.isFinite(end?.value2)),
                       `${ATTRIBUTES[one.type]}: bad value ${JSON.stringify(end)}`);
            }
            one.id = this.nextId++;
            one.name = ATTRIBUTES[one.type];
            this.running.push(one);
            this.started.push(one);
            return one.id;
        });
    }
    drop(ids) { this.running = this.running.filter(a => !ids.includes(a.id)); }
    // the time passes: KWin says "ended" once for each attribute
    finish() {
        const over = this.running;
        this.running = [];
        over.forEach(a => this.effect.animationEnded.emit(a.window, 0));
        for (const w of this.windows) {
            expect(!w.data[5] && !w.data[7], `blur still forced on ${w.windowClass}`);
        }
    }
    take() { const names = this.started.map(a => a.name); this.started = []; return names; }
    window(props = {}, { old = false } = {}) {
        const w = { windowClass: "app app", visible: true, managed: true, data: {},
                    geometry: { x: 100, y: 100, width: 800, height: 500 }, iconGeometry: { x: 400, y: 860, width: 36, height: 36 },
                    screen: strict("screen", { geometry: { x: 0, y: 0, width: 1600, height: 900 } }),
                    minimizedChanged: signal(), windowMaximizedStateChanged: signal(),
                    windowMaximizedStateAboutToChange: signal(), windowFrameGeometryChanged: signal() };
        WINDOW_FLAGS.forEach(f => { w[f] = false; });
        if (!old) { NEWER_FLAGS.forEach(f => { w[f] = false; }); }
        w.setData = (role, value) => { w.data[role] = value; };
        Object.assign(w, props);
        // KWin lets scripts keep notes on a window: the Lunaria ones
        Object.defineProperty(w, "expandedGeometry", { get: () => {
            const r = w.geometry, m = r.width === 1600 ? 0 : 40;
            return { x: r.x - m, y: r.y - m, width: r.width + 2 * m, height: r.height + 2 * m };
        } });
        const seen = strict("window", w, key => key.startsWith("lunaria") || NEWER_FLAGS.includes(key));
        this.windows.push(seen);
        this.effects.windowAdded.emit(seen);
        return seen;
    }
    resize(w, rect) {
        const old = w.geometry;
        w.geometry = rect;
        w.windowFrameGeometryChanged.emit(w, old);
    }
    maximize(w, rect) {
        w.windowMaximizedStateAboutToChange.emit(w, true, true);
        this.resize(w, rect);
        w.windowMaximizedStateChanged.emit(w, true, true);
    }
}

const HALF = { x: 0, y: 0, width: 800, height: 850 };
const FULL = { x: 0, y: 0, width: 1600, height: 850 };
const FREE = { x: 200, y: 150, width: 700, height: 400 };

const scenarios = {
    lunaria_open(s) {
        const w = s.window({ normalWindow: true, hasDecoration: true });
        const opened = s.take();
        s.finish();
        s.effects.windowClosed.emit(w);
        const closed = s.take();
        s.finish();
        s.window({ popupWindow: true, managed: false });
        expect(s.take().length === 0, "a menu is left to lunaria_popups");
        return [opened, closed];
    },
    lunaria_minimize(s) {
        const w = s.window({ normalWindow: true });
        w.minimized = true; w.minimizedChanged.emit(w);
        const down = s.take();
        w.minimized = false; w.minimizedChanged.emit(w);
        expect(s.take().length === 0, "restoring on the way turns the animation back");
        s.finish();
        w.minimized = true; w.minimizedChanged.emit(w); s.finish(); s.take();
        w.minimized = false; w.minimizedChanged.emit(w);
        const up = s.take();
        s.finish();
        w.iconGeometry = { x: 0, y: 0, width: 0, height: 0 };
        w.minimized = true; w.minimizedChanged.emit(w);
        const noIcon = s.take();
        s.finish();
        return [down, up, noIcon];
    },
    lunaria_popups(s) {
        const all = [];
        for (const props of [{ popupWindow: true }, { tooltip: true, popupWindow: true }, { onScreenDisplay: true },
                             { notification: true }, { managed: false }, { outline: true }]) {
            const w = s.window(props);
            all.push(s.take());
            s.finish();
            s.effects.windowClosed.emit(w);
            expect(s.take().every(n => n === "Opacity"), "popups leave with a fade only");
            s.finish();
        }
        s.window({ popupWindow: true }, { old: true });
        s.take(); s.finish();
        s.window({ normalWindow: true });
        s.window({ popupWindow: true, windowClass: "spectacle org.kde.spectacle" });
        expect(s.take().length === 0, "windows and Spectacle are left alone");
        // the popups of the bar: KWin's sliding popups takes them over
        const w = s.window({ popupWindow: true });
        s.grabs.get(w) && (s.grabs.get(w)[1] = "other");
        s.effects.windowDataChanged.emit(w, 1);
        expect(s.running.every(a => a.from === a.to) && !w.data[5], "taken over by another effect");
        s.take();
        if (s.speed === 0) { return all; }
        // ... and leaves pieces on the screen: it is drawn again after both slides
        let sweeps = 0;
        s.effects.addRepaintFull = () => { sweeps++; };
        s.finish();
        expect(sweeps === 1, "the screen is not drawn again after the slide");
        s.effects.windowDeleted.emit(w);
        expect(sweeps === 2, "the screen is not drawn again once the popup is gone");
        return all;
    },
    lunaria_resize(s) {
        const w = s.window({ normalWindow: true });
        s.maximize(w, FULL);
        const big = s.take();
        s.maximize(w, FREE);        // again before the end
        const back = s.take();
        s.finish();
        s.resize(w, HALF);
        const half = s.take();
        s.finish();
        s.resize(w, { ...HALF, x: 800 });
        const across = s.take();
        s.finish();
        s.resize(w, FREE);
        const free = s.take();
        s.finish();
        s.resize(w, { ...FREE, width: 900 });
        expect(s.take().length === 0, "an app that resizes its window is left alone");
        s.resize(w, HALF); s.finish(); s.take();
        w.resize = true;
        s.resize(w, { ...HALF, width: 700 });
        expect(s.take().length === 0, "nothing while the user resizes");
        return [big, back, half, across, free];
    }
};

const names = fs.readdirSync(path.join(ROOT, "kwin-effects")).sort();
for (const name of names) {
    if (!scenarios[name]) {
        where = name;
        expect(false, "add a scenario for this effect");
        continue;
    }
    for (const speed of [1, 0.25, 4, 0]) {
        for (const reduced of [false, true]) {
            for (const shaders of [true, false]) {
                where = `${name}, speed ${speed}${reduced ? ", reduced motion" : ""}${shaders ? "" : ", no shaders"}`;
                try {
                    const steps = scenarios[name](new Session(name, { speed, reduced, shaders }));
                    steps.forEach((step, i) => {
                        expect(speed === 0 ? step.length === 0 : step.length > 0, `step ${i + 1} played ${step.join(", ") || "nothing"}`);
                        expect(!reduced || !step.some(n => MOVES.includes(n)), `step ${i + 1} moves: ${step.join(", ")}`);
                    });
                    if (speed && !reduced) {
                        expect(steps.some(step => step.some(n => MOVES.includes(n))), "nothing moves");
                    }
                } catch (e) {
                    expect(false, e.stack.split("\n").slice(0, 3).join(" "));
                }
            }
        }
    }
}
where = "lunaria_popups, Plasma 6.8";
const recent = new Session("lunaria_popups", { loaded: ["slidingnotifications"] });
recent.window({ notification: true });
expect(recent.take().length === 0, "notifications are left to Plasma's effect when it runs");

if (failures) {
    process.exit(1);
}
console.log(`ok: ${names.length} effects, ${checks} checks`);
