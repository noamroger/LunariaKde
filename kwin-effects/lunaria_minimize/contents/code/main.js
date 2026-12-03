// Lunaria: minimize / restore windows to and from their taskbar icon.
// Minimize: the window shrinks while sliding toward the icon (InQuart curve).
// Restore: it springs out of the icon with a slight bounce (OutBack).
"use strict";

const lunariaMinimize = {
    loadConfig() {
        lunariaMinimize.minDuration = animationTime(effect.readConfig("MinimizeDuration", 300));
        lunariaMinimize.restoreDuration = animationTime(effect.readConfig("RestoreDuration", 380));
    },

    offset(windowRect, iconRect) {
        return {
            value1: iconRect.x - windowRect.x - (windowRect.width - iconRect.width) / 2,
            value2: iconRect.y - windowRect.y - (windowRect.height - iconRect.height) / 2
        };
    },

    minimize(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        const icon = window.iconGeometry;
        if (icon.width == 0 || icon.height == 0) {
            return;
        }
        if (window.lunariaRestore) {
            if (redirect(window.lunariaRestore, Effect.Backward)) {
                return;
            }
            cancel(window.lunariaRestore);
            delete window.lunariaRestore;
        }
        if (window.lunariaMin) {
            if (redirect(window.lunariaMin, Effect.Forward)) {
                return;
            }
            cancel(window.lunariaMin);
        }
        const rect = window.geometry;
        window.setData(Effect.WindowForceBlurRole, true);
        window.lunariaMin = animate({
            window: window,
            duration: lunariaMinimize.minDuration,
            keepAlive: false,
            animations: [
                { type: Effect.Size, curve: QEasingCurve.InQuart,
                  from: { value1: rect.width, value2: rect.height },
                  to: { value1: icon.width, value2: icon.height } },
                { type: Effect.Translation, curve: QEasingCurve.InCubic,
                  from: { value1: 0, value2: 0 }, to: lunariaMinimize.offset(rect, icon) },
                { type: Effect.Opacity, curve: QEasingCurve.InQuint, from: 1, to: 0 }
            ]
        });
    },

    restore(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        const icon = window.iconGeometry;
        if (icon.width == 0 || icon.height == 0) {
            return;
        }
        if (window.lunariaMin) {
            if (redirect(window.lunariaMin, Effect.Backward)) {
                return;
            }
            cancel(window.lunariaMin);
            delete window.lunariaMin;
        }
        if (window.lunariaRestore) {
            if (redirect(window.lunariaRestore, Effect.Forward)) {
                return;
            }
            cancel(window.lunariaRestore);
        }
        const rect = window.geometry;
        window.setData(Effect.WindowForceBlurRole, true);
        window.lunariaRestore = animate({
            window: window,
            duration: lunariaMinimize.restoreDuration,
            keepAlive: false,
            animations: [
                { type: Effect.Size, curve: QEasingCurve.OutBack,
                  from: { value1: icon.width, value2: icon.height },
                  to: { value1: rect.width, value2: rect.height } },
                { type: Effect.Translation, curve: QEasingCurve.OutCubic,
                  from: lunariaMinimize.offset(rect, icon), to: { value1: 0, value2: 0 } },
                { type: Effect.Opacity, curve: QEasingCurve.OutCubic, from: 0, to: 1 }
            ]
        });
    },

    watch(window) {
        window.minimizedChanged.connect(() => {
            if (window.minimized) {
                lunariaMinimize.minimize(window);
            } else {
                lunariaMinimize.restore(window);
            }
        });
    },

    init() {
        effect.configChanged.connect(lunariaMinimize.loadConfig);
        effect.animationEnded.connect(window => window.setData(Effect.WindowForceBlurRole, null));
        effects.windowAdded.connect(lunariaMinimize.watch);
        for (const window of effects.stackingOrder) {
            lunariaMinimize.watch(window);
        }
        lunariaMinimize.loadConfig();
    }
};

lunariaMinimize.init();
