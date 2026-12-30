import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_appIcons: appIcons.checked
    property alias cfg_phonePill: phonePill.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: appIcons
            Kirigami.FormData.label: i18n("Status pill:")
            text: i18n("Show the background apps")
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Plasma's system tray is hidden while this is on. It comes back when you edit the panel.")
        }
        QQC2.CheckBox {
            id: phonePill
            Kirigami.FormData.label: i18n("Phone:")
            text: i18n("Show a pill when a phone is connected (KDE Connect)")
        }
    }
}
