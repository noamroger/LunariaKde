// Lunaria: menus, tooltips and other small surfaces (replaces KWin's
// "Fading Popups"). Menus and lists grow a little out of the pointer while they
// fade in; tooltips, notifications and the volume pill only fade, and
// everything leaves with a short fade.
// The popups of the bar slide out of it instead: KWin's "Sliding Popups" takes
// them first, with the durations set in install.d/42-effects.sh.
// Reduced motion (set-motion.sh): nothing moves, only the fades stay.
"use strict";

// >>> motion tokens, written by tools/lunaria/motion.py: do not edit
const DURATION = { press: 120, hover: 150, resize: 260, reveal: 360, leave: 200, scene: 900, loop: 1600 };
// <<<
const CURVE = QEasingCurve.OutCubic;
const GROW_FROM = 0.96;
const TRAVEL = 8;       // px, away from the pointer

const ignored = [
    // screens with an animation of their own
    "ksmserver ksmserver",
    "ksmserver-logout-greeter ksmserver-logout-greeter",
    "kscreenlocker_greet kscreenlocker_greet",
    "ksplashqml ksplashqml",
    // Spectacle can take a screenshot from a menu: it must be gone at once
    "spectacle org.kde.spectacle",
    "spectacle spectacle",
];

// "grow", "fade", or "" for the windows of the other effects
function styleOf(window) {
    if (ignored.indexOf(window.windowClass) !== -1 || window.lockScreen) {
        return "";
    }
    if (window.tooltip || window.outline || window.splash || window.toolbar || window.onScreenDisplay) {
        return "fade";
    }
    if (window.notification || window.criticalNotification) {
        // Plasma 6.8 has an effect for them
        return effects.isEffectLoaded("slidingnotifications") ? "" : "fade";
    }
    if (window.popupWindow || window.appletPopup) {
        return "grow";
    }
    // On X11, lists and previews that place themselves. Not the "utility"
    // ones, such as the address list of Firefox, which changes at each key.
    return !window.managed && !window.utility ? "grow" : "";
}

class LunariaPopupsEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.onEnded.bind(this));
        effects.windowAdded.connect(this.onAdded.bind(this));
        effects.windowClosed.connect(this.onClosed.bind(this));
        effects.windowDeleted.connect(this.onDeleted.bind(this));
        effects.windowDataChanged.connect(this.onDataChanged.bind(this));
        this.loadConfig();
    }

    loadConfig() {
        this.instant = animationTime(1000) <= 1;    // animation speed "Instant"
        this.reduced = effect.readConfig("ReducedMotion", false);
        this.inDuration = animationTime(DURATION.hover);
        this.outDuration = animationTime(DURATION.press);
    }

    // which way it comes: down from a pointer above it, up from one below
    static travel(window) {
        const rect = window.geometry;
        const y = effects.cursorPos.y;
        if (y < rect.y + rect.height * 0.1) {
            return -TRAVEL;
        }
        return y > rect.y + rect.height * 0.9 ? TRAVEL : 0;
    }

    onAdded(window) {
        if (this.instant || effects.hasActiveFullScreenEffect || !window.visible) {
            return;
        }
        const style = styleOf(window);
        if (!style) {
            return;
        }
        if (!effect.grab(window, Effect.WindowAddedGrabRole)) {
            this.sweepLater(window);
            return;
        }
        const animations = [{ type: Effect.Opacity, from: 0, to: 1 }];
        if (style === "grow" && !this.reduced) {
            animations.push({ type: Effect.Scale, from: GROW_FROM, to: 1 },
                            { type: Effect.Translation, from: { value1: 0, value2: LunariaPopupsEffect.travel(window) },
                              to: { value1: 0, value2: 0 } });
        }
        window.setData(Effect.WindowForceBlurRole, true);
        window.lunariaPopupIn = animate({ window: window, duration: this.inDuration, curve: CURVE,
                                          animations: animations });
    }

    onClosed(window) {
        if (this.instant || effects.hasActiveFullScreenEffect || !window.visible || window.skipsCloseAnimation) {
            return;
        }
        if (!styleOf(window) || !effect.grab(window, Effect.WindowClosedGrabRole)) {
            return;
        }
        window.lunariaPopupOut = animate({ window: window, duration: this.outDuration, curve: CURVE,
                                           animations: [{ type: Effect.Opacity, from: 1, to: 0 }] });
    }

    // "Sliding Popups" leaves a strip of the popup in the gap between it and the
    // floating bar: draw the screen again once the popup is in place, and once
    // it is gone. The animation from 1 to 1 only waits.
    sweepLater(window) {
        window.lunariaSlides = true;
        window.lunariaSweep = animate({ window: window, duration: animationTime(DURATION.reveal), curve: CURVE,
                                        animations: [{ type: Effect.Opacity, from: 1, to: 1 }] });
    }

    onEnded(window) {
        window.setData(Effect.WindowForceBlurRole, null);
        if (window.lunariaSweep) {
            delete window.lunariaSweep;
            effects.addRepaintFull();
        }
    }

    onDeleted(window) {
        if (window.lunariaSlides) {
            effects.addRepaintFull();
        }
    }

    // another effect takes the window over
    onDataChanged(window, role) {
        const name = role == Effect.WindowAddedGrabRole ? "lunariaPopupIn"
                   : role == Effect.WindowClosedGrabRole ? "lunariaPopupOut" : "";
        if (name && window[name] && effect.isGrabbed(window, role)) {
            cancel(window[name]);
            delete window[name];
            window.setData(Effect.WindowForceBlurRole, null);
            if (role == Effect.WindowAddedGrabRole) {
                this.sweepLater(window);
            }
        }
    }
}

new LunariaPopupsEffect();
