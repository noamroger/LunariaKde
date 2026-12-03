// Lunaria: window open / close animation.
// Open: the window rises a few pixels while growing, with a slight overshoot
// (OutBack curve) and a fade. Close: it shrinks and fades out faster.
// Inspired by the behaviour of KWin's "scale" effect.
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
    }

    loadConfig() {
        this.openDuration = animationTime(effect.readConfig("OpenDuration", 340));
        this.closeDuration = animationTime(effect.readConfig("CloseDuration", 200));
        this.inScale = effect.readConfig("InScale", 0.86);
        this.outScale = effect.readConfig("OutScale", 0.9);
        this.lift = effect.readConfig("Lift", 18);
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
        window.lunariaIn = animate({
            window: window,
            duration: this.openDuration,
            animations: [
                { type: Effect.Scale, curve: QEasingCurve.OutBack, from: this.inScale },
                { type: Effect.Translation, curve: QEasingCurve.OutCubic,
                  from: { value1: 0, value2: this.lift }, to: { value1: 0, value2: 0 } },
                { type: Effect.Opacity, curve: QEasingCurve.OutCubic, from: 0 }
            ]
        });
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
        window.lunariaOut = animate({
            window: window,
            duration: this.closeDuration,
            curve: QEasingCurve.InCubic,
            animations: [
                { type: Effect.Scale, to: this.outScale },
                { type: Effect.Translation, from: { value1: 0, value2: 0 },
                  to: { value1: 0, value2: this.lift / 2 } },
                { type: Effect.Opacity, to: 0 }
            ]
        });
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
