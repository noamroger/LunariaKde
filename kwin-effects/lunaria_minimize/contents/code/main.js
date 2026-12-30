// Lunaria: minimize / restore windows to and from their taskbar icon.
// Minimize: the window shrinks into the icon. Restore: it comes back out of it.
// On the way the window turns into frosted glass (shaders/lunaria_glass.frag).
// A window without an icon in the bar shrinks a little and fades on the spot.
// Reduced motion (set-motion.sh): a short fade, nothing moves.
"use strict";

// >>> motion tokens, written by tools/lunaria/motion.py: do not edit
const DURATION = { press: 120, hover: 150, resize: 260, reveal: 360, leave: 200, scene: 900, loop: 1600 };
// <<<
const CURVE = QEasingCurve.OutCubic;

class LunariaMinimizeEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(window => window.setData(Effect.WindowForceBlurRole, null));
        this.loadConfig();
        this.shader = LunariaMinimizeEffect.loadShader();
        effects.windowAdded.connect(this.manage.bind(this));
        for (const window of effects.stackingOrder) {
            this.manage(window);
        }
    }

    static loadShader() {
        try {
            return effect.addFragmentShader(Effect.MapTexture | Effect.Modulate | Effect.AdjustSaturation,
                                            "lunaria_glass.frag");
        } catch (e) {
            print("Lunaria: glass shader unavailable, using a plain animation: " + e);
            return 0;
        }
    }

    loadConfig() {
        this.instant = animationTime(1000) <= 1;    // animation speed "Instant"
        this.reduced = effect.readConfig("ReducedMotion", false);
        this.duration = animationTime(this.reduced ? DURATION.hover : DURATION.reveal);
    }

    manage(window) {
        window.minimizedChanged.connect(() => {
            if (window.minimized) {
                this.start(window, "lunariaMin", "lunariaRestore");
            } else {
                this.start(window, "lunariaRestore", "lunariaMin");
            }
        });
    }

    // name: the animation to start, opposite: the one it undoes
    start(window, name, opposite) {
        if (this.instant || effects.hasActiveFullScreenEffect) {
            return;
        }
        if (window[opposite]) {
            if (redirect(window[opposite], Effect.Backward)) {
                return;
            }
            cancel(window[opposite]);
            delete window[opposite];
        }
        if (window[name]) {
            if (redirect(window[name], Effect.Forward)) {
                return;
            }
            cancel(window[name]);
        }
        const out = name === "lunariaMin";
        const step = (settings, shown, hidden) => Object.assign(settings, out ? { from: shown, to: hidden }
                                                                              : { from: hidden, to: shown });
        const animations = [step({ type: Effect.Opacity }, 1, 0)];
        const icon = window.iconGeometry;
        const rect = window.geometry;
        if (this.reduced) {
            // only the fade
        } else if (icon.width == 0 || icon.height == 0) {
            animations.push(step({ type: Effect.Scale }, 1, 0.9));
        } else {
            animations.push(
                step({ type: Effect.Size }, { value1: rect.width, value2: rect.height },
                     { value1: icon.width, value2: icon.height }),
                step({ type: Effect.Translation }, { value1: 0, value2: 0 },
                     { value1: icon.x - rect.x - (rect.width - icon.width) / 2,
                       value2: icon.y - rect.y - (rect.height - icon.height) / 2 }));
        }
        const settings = { window: window, duration: this.duration, curve: CURVE, keepAlive: false,
                           animations: animations };
        if (this.shader && !this.reduced) {
            settings.fragmentShader = this.shader;
            animations.push(step({ type: Effect.ShaderUniform, uniform: "glass" }, 0, 1));
        }
        window.setData(Effect.WindowForceBlurRole, true);
        window[name] = animate(settings);
    }
}

new LunariaMinimizeEffect();
