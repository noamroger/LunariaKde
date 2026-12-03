// Lunaria: window open / close animation.
// Open: the window appears as a frosted, see-through glass pane that rises
// and grows with a bounce (OutBack), then the glass clears to reveal the
// content. Close: the window frosts over, sinks and fades out.
// The glass look comes from shaders/lunaria_glass.frag; without OpenGL
// shaders the effect falls back to zoom, slide and fade only.
"use strict";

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

    glass(from, to, curve) {
        return this.shader ? [{ type: Effect.ShaderUniform, uniform: "glass", from: from, to: to, curve: curve }] : [];
    }

    loadConfig() {
        this.openDuration = animationTime(effect.readConfig("OpenDuration", 520));
        this.closeDuration = animationTime(effect.readConfig("CloseDuration", 300));
        this.inScale = effect.readConfig("InScale", 0.74);
        this.outScale = effect.readConfig("OutScale", 0.84);
        this.lift = effect.readConfig("Lift", 70);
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

    force(window) {
        window.setData(Effect.WindowForceBackgroundContrastRole, true);
        window.setData(Effect.WindowForceBlurRole, true);
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBackgroundContrastRole, null);
        window.setData(Effect.WindowForceBlurRole, null);
    }

    onAdded(window) {
        if (effects.hasActiveFullScreenEffect || !LunariaOpenEffect.wants(window) || !window.visible) {
            return;
        }
        if (effect.isGrabbed(window, Effect.WindowAddedGrabRole)) {
            return;
        }
        this.force(window);
        const settings = {
            window: window,
            duration: this.openDuration,
            animations: [
                { type: Effect.Scale, curve: QEasingCurve.OutBack, from: this.inScale },
                { type: Effect.Translation, curve: QEasingCurve.OutQuart,
                  from: { value1: 0, value2: this.lift }, to: { value1: 0, value2: 0 } },
                { type: Effect.Opacity, curve: QEasingCurve.OutQuad, from: 0, to: 1 }
            ].concat(this.glass(1, 0, QEasingCurve.InOutCubic))
        };
        if (this.shader) {
            settings.fragmentShader = this.shader;
        }
        window.lunariaIn = animate(settings);
    }

    onClosed(window) {
        if (effects.hasActiveFullScreenEffect || !LunariaOpenEffect.wants(window)) {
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
        this.force(window);
        const settings = {
            window: window,
            duration: this.closeDuration,
            curve: QEasingCurve.InCubic,
            animations: [
                { type: Effect.Scale, to: this.outScale },
                { type: Effect.Translation, from: { value1: 0, value2: 0 },
                  to: { value1: 0, value2: this.lift / 2 } },
                { type: Effect.Opacity, curve: QEasingCurve.InQuad, to: 0 }
            ].concat(this.glass(0, 1, QEasingCurve.OutCubic))
        };
        if (this.shader) {
            settings.fragmentShader = this.shader;
        }
        window.lunariaOut = animate(settings);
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
