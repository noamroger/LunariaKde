### Added
- **Windows glide to their new size.** Maximizing, going full screen, or sending a window to a half or a quarter of the screen (and back) is now one smooth movement. Plasma does not animate halves and quarters at all.
- **Menus grow out of the pointer.** Menus and lists rise from where you clicked, tooltips fade, and they leave quickly.
- **Reduced motion.** `set-motion.sh reduced` (or `install.sh --reduce-motion`) keeps short fades only: no window, menu, desktop or widget moves. `set-motion.sh full` brings the movements back. Your choice is kept at the next update.

### Changed
- **One motion for the whole desktop.** Windows, popups, menus, notifications and widgets now share one curve and one set of durations. They start fast, end softly and no longer bounce, as on LunariaOS.
- **The animation speed of System Settings applies everywhere.** Widgets follow it too, at once, and "Instant" turns every Lunaria animation off. An update no longer sets it back to normal.
- Windows without an icon in the bar fade away when minimized, instead of vanishing.

### For developers
- Durations are in `DURATION` in `tools/lunaria/tokens.py`. `Theme.duration...` already follows KDE's speed: never multiply it. `Theme.still` is for the `running` of endless animations.
- `tools/lunaria/motion.py` writes the durations in the KWin effects and in the installer. `node tools/check-effects.js` plays every effect without KWin.
