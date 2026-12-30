// Lunaria: window open / close animation.
// Open: the window appears as a frosted, see-through glass pane that rises and
// grows, then the glass clears to reveal the content. Close: the window frosts
// over, sinks a little and fades out.
// The glass look comes from shaders/lunaria_glass.frag; without OpenGL
// shaders the effect falls back to zoom, slide and fade only.
// Reduced motion (set-motion.sh): a short fade, nothing moves.
"use strict";

// >>> motion tokens, written by tools/lunaria/motion.py: do not edit
const DURATION = { press: 120, hover: 150, resize: 260, reveal: 360, leave: 200, scene: 900, loop: 1600 };
// <<<
const CURVE = QEasingCurve.OutCubic;

const ignored = {
    "ksmserver ksmserver": true,
    "ksmserver-logout-greeter ksmserver-logout-greeter": true,
    "ksplashqml ksplashqml": true,
};

class LunariaOpenEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.cleanup.bind(this));
        effects.windowAdded.connect(this.onAdded.bind(this));
        effects.windowClosed.connect(this.onClosed.bind(this));
        effects.windowDataChanged.connect(this.onDataChanged.bind(this));
        this.loadConfig();
        this.shader = LunariaOpenEffect.loadShader();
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
        this.openDuration = animationTime(this.reduced ? DURATION.hover : DURATION.reveal);
        this.closeDuration = animationTime(this.reduced ? DURATION.press : DURATION.leave);
        this.inScale = effect.readConfig("InScale", 0.9);
        this.outScale = effect.readConfig("OutScale", 0.94);
        this.lift = effect.readConfig("Lift", 36);
    }

    static wants(window) {
        if (window.windowClass == "plasmashell plasmashell"
                || window.windowClass == "plasmashell org.kde.plasmashell") {
            return window.hasDecoration;
        }
        if (ignored[window.windowClass] || window.windowClass.indexOf("spectacle") !== -1) {
            return false;
        }
        if (window.hasDecoration) {
            return true;
        }
        if (window.popupWindow || window.lockScreen || window.outline || !window.managed) {
            return false;
        }
        return window.normalWindow || window.dialog;
    }

    run(window, duration, animations, glassFrom, glassTo) {
        const settings = { window: window, duration: duration, curve: CURVE, animations: animations };
        if (this.shader && !this.reduced) {
            settings.fragmentShader = this.shader;
            animations.push({ type: Effect.ShaderUniform, uniform: "glass", from: glassFrom, to: glassTo });
        }
        window.setData(Effect.WindowForceBackgroundContrastRole, true);
        window.setData(Effect.WindowForceBlurRole, true);
        return animate(settings);
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBackgroundContrastRole, null);
        window.setData(Effect.WindowForceBlurRole, null);
        // a window that changes its size while it opens leaves pieces of its
        // blur on the desktop around it
        effects.addRepaintFull();
    }

    onAdded(window) {
        if (this.instant || effects.hasActiveFullScreenEffect || !LunariaOpenEffect.wants(window) || !window.visible) {
            return;
        }
        if (effect.isGrabbed(window, Effect.WindowAddedGrabRole)) {
            return;
        }
        const animations = [{ type: Effect.Opacity, from: 0, to: 1 }];
        if (!this.reduced) {
            animations.push({ type: Effect.Scale, from: this.inScale, to: 1 },
                            { type: Effect.Translation, from: { value1: 0, value2: this.lift },
                              to: { value1: 0, value2: 0 } });
        }
        window.lunariaIn = this.run(window, this.openDuration, animations, 1, 0);
    }

    onClosed(window) {
        if (this.instant || effects.hasActiveFullScreenEffect || !LunariaOpenEffect.wants(window)) {
            return;
        }
        if (!window.visible || window.skipsCloseAnimation) {
            return;
        }
        if (effect.isGrabbed(window, Effect.WindowClosedGrabRole)) {
            return;
        }
        if (window.lunariaIn) {
            cancel(window.lunariaIn);
            delete window.lunariaIn;
        }
        const animations = [{ type: Effect.Opacity, from: 1, to: 0 }];
        if (!this.reduced) {
            animations.push({ type: Effect.Scale, from: 1, to: this.outScale },
                            { type: Effect.Translation, from: { value1: 0, value2: 0 },
                              to: { value1: 0, value2: this.lift / 2 } });
        }
        window.lunariaOut = this.run(window, this.closeDuration, animations, 0, 1);
    }

    onDataChanged(window, role) {
        if (role == Effect.WindowAddedGrabRole && window.lunariaIn && effect.isGrabbed(window, role)) {
            cancel(window.lunariaIn);
            delete window.lunariaIn;
            this.cleanup(window);
        } else if (role == Effect.WindowClosedGrabRole && window.lunariaOut && effect.isGrabbed(window, role)) {
            cancel(window.lunariaOut);
            delete window.lunariaOut;
            this.cleanup(window);
        }
    }
}

new LunariaOpenEffect();
