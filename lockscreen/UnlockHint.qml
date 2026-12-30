// The other ways to unlock this computer. Loaded by LockScreen.qml with a Loader.
import QtQuick
import org.kde.kscreenlocker as ScreenLocker

QtObject {
    readonly property int kinds: authenticator.authenticatorTypes
    readonly property string text: {
        const domain = "plasma_shell_org.kde.plasma.desktop";
        if (kinds & ScreenLocker.Authenticator.Fingerprint) {
            return i18ndc(domain, "@info:usagetip", "(or scan your fingerprint on the reader)");
        }
        if (kinds & ScreenLocker.Authenticator.Smartcard) {
            return i18ndc(domain, "@info:usagetip", "(or scan your smartcard)");
        }
        return "";
    }
}
