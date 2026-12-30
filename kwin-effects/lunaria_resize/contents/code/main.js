// Lunaria: a window that KWin resizes glides to its new place, with a cross-fade
// between its old and new content. Replaces KWin's "Maximize" and "Full Screen",
// and also covers what KWin does not animate: windows sent to a half or a
// quarter of the screen, and back.
// Reduced motion (set-motion.sh): only the cross-fade.
"use strict";

// >>> motion tokens, written by tools/lunaria/motion.py: do not edit
const DURATION = { press: 120, hover: 150, resize: 260, reveal: 360, leave: 200, scene: 900, loop: 1600 };
// <<<
const CURVE = QEasingCurve.OutCubic;
const JUMP = 40;        // px: less is a window that adjusts itself

const near = (a, b) => Math.abs(a - b) <= 2;
const copy = rect => ({ x: rect.x, y: rect.y, width: rect.width, height: rect.height });

// true when the window fills the screen, or a half or a quarter of it. Effects
// cannot ask KWin for its tiles or for the room left by the bar: this allows
// for a bar and for gaps between tiles.
function isSnapped(rect, window) {
    const area = window.screen ? window.screen.geometry : null;
    if (!area || !area.width || !area.height) {
        return false;
    }
    const about = (size, whole) => size > whole * 0.86 || (size > whole * 0.42 && size <= whole * 0.5);
    const touches = (start, size, from, whole) => Math.abs(start - from) <= whole * 0.03
        || Math.abs(start + size - from - whole) <= whole * 0.12;
    return about(rect.width, area.width) && about(rect.height, area.height)
        && touches(rect.x, rect.width, area.x, area.width) && touches(rect.y, rect.height, area.y, area.height);
}

// room the shadow takes around the window
function shadowOf(window) {
    const outside = window.expandedGeometry, frame = window.geometry;
    return { width: outside.width - frame.width, height: outside.height - frame.height };
}

// A maximized window has no shadow. KWin draws the old picture, shadow included,
// as if it had the new shadow: too small when maximizing, too big when
// restoring. This is the size to start from for the picture to look unchanged.
function startOf(old, oldShadow, newShadow) {
    const width = old.width * (old.width + oldShadow.width) / (old.width + newShadow.width);
    const height = old.height * (old.height + oldShadow.height) / (old.height + newShadow.height);
    return { x: old.x - (width - old.width) / 2, y: old.y - (height - old.height) / 2, width: width, height: height };
}

class LunariaResizeEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.onEnded.bind(this));
        this.loadConfig();
        effects.windowAdded.connect(this.manage.bind(this));
        for (const window of effects.stackingOrder) {
            this.manage(window);
        }
    }

    loadConfig() {
        this.instant = animationTime(1000) <= 1;    // animation speed "Instant"
        this.reduced = effect.readConfig("ReducedMotion", false);
        this.duration = animationTime(this.reduced ? DURATION.hover : DURATION.resize);
    }

    manage(window) {
        window.windowMaximizedStateAboutToChange.connect(this.onAboutToMaximize.bind(this));
        window.windowMaximizedStateChanged.connect(this.onMaximized.bind(this));
        window.windowFrameGeometryChanged.connect(this.onGeometryChanged.bind(this));
    }

    wants(window) {
        return !this.instant && window.visible && window.managed && !window.minimized
            && (window.normalWindow || window.dialog) && !effects.hasActiveFullScreenEffect;
    }

    stop(window) {
        for (const name of ["lunariaMove", "lunariaFade", "lunariaHold"]) {
            if (window[name]) {
                cancel(window[name]);
                delete window[name];
            }
        }
    }

    onEnded(window) {
        if (window.lunariaHold) {       // the first frame is drawn, see glide
            delete window.lunariaHold;
            window.setData(Effect.WindowForceBlurRole, true);
            return;
        }
        window.setData(Effect.WindowForceBlurRole, null);
        delete window.lunariaFrom;
        delete window.lunariaTarget;
    }

    // keeps a picture of the window as it is now, and fades it out
    fade(window) {
        window.lunariaFade = animate({ window: window, duration: this.duration, curve: CURVE,
                                       animations: [{ type: Effect.CrossFadePrevious, from: 0, to: 1 }] });
    }

    glide(window, from) {
        const to = window.geometry;
        window.lunariaTarget = copy(to);
        // On the first frame KWin does not draw the new window yet, only its
        // blur: a frame around the old picture, dark where it leaves the screen.
        // So the blur waits for the end of an animation that changes nothing.
        window.lunariaHold = animate({ window: window, duration: 1, curve: CURVE,
                                       animations: [{ type: Effect.Opacity, from: 1, to: 1 }] });
        if (!this.reduced) {
            window.lunariaMove = animate({ window: window, duration: this.duration, curve: CURVE, animations: [
                { type: Effect.Size, from: { value1: from.width, value2: from.height },
                  to: { value1: to.width, value2: to.height } },
                { type: Effect.Translation, to: { value1: 0, value2: 0 },
                  from: { value1: from.x - to.x - (to.width - from.width) / 2,
                          value2: from.y - to.y - (to.height - from.height) / 2 } }
            ] });
        }
        // both end on the same frame
        if (window.lunariaFade) {
            retarget(window.lunariaFade, 1, this.duration);
        }
    }

    // KWin says it before maximizing: the picture has the old size
    onAboutToMaximize(window) {
        if (!this.wants(window)) {
            return;
        }
        this.stop(window);
        window.lunariaFrom = copy(window.geometry);
        window.lunariaShadow = shadowOf(window);
        this.fade(window);
    }

    onMaximized(window) {
        if (!window.lunariaFrom) {
            return;
        }
        const from = window.lunariaFrom;
        delete window.lunariaFrom;
        this.glide(window, this.reduced ? from : startOf(from, window.lunariaShadow, shadowOf(window)));
    }

    // full screen, halves and quarters: only told once it is done
    onGeometryChanged(window, old) {
        if (window.lunariaFrom) {
            return;     // onMaximized comes next
        }
        const now = window.geometry;
        const target = window.lunariaTarget;
        if (target && ["x", "y", "width", "height"].every(side => near(now[side], target[side]))) {
            return;
        }
        if (target) {
            this.stop(window);      // resized again on the way
            this.onEnded(window);
        }
        if (!this.wants(window) || window.move || window.resize) {
            return;
        }
        const jump = (...sides) => sides.some(side => Math.abs(now[side] - old[side]) >= JUMP);
        const from = isSnapped(old, window);
        const to = isSnapped(now, window);
        // same size, other place: only from one half of the screen to another
        if (!(jump("width", "height") && (from || to)) && !(jump("x", "y") && from && to)) {
            return;
        }
        this.stop(window);
        this.fade(window);
        this.glide(window, old);
    }
}

new LunariaResizeEffect();
