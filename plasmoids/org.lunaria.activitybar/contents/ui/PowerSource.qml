// Power profiles and "keep awake", from Plasma's battery applet library
// (Plasma 6.2+). Loaded through a Loader: without it both are hidden.
import QtQuick
import org.kde.plasma.private.batterymonitor

Item {
    readonly property var profiles: control.profiles
    readonly property bool available: profiles.length > 1
    readonly property string profile: control.activeProfile
    readonly property bool awake: inhibition.isManuallyInhibited

    function setProfile(name) { control.setProfile(name); }
    function nextProfile() {
        setProfile(profiles[(profiles.indexOf(profile) + 1) % profiles.length]);
    }
    function setAwake(on) {
        if (on) inhibition.inhibit(i18n("Kept awake from the control center"));
        else inhibition.uninhibit();
    }
    function title(name) {
        return name === "power-saver" ? i18n("Power saver")
            : name === "performance" ? i18n("Performance") : i18n("Balanced");
    }
    function icon(name) {
        return name === "power-saver" ? "battery-profile-powersave-symbolic"
            : name === "performance" ? "battery-profile-performance-symbolic" : "battery-profile-balanced-symbolic";
    }

    PowerProfilesControl { id: control; isSilent: true }
    InhibitionControl { id: inhibition; isSilent: true }
}
