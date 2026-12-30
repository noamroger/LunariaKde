// Settings of the Index launcher
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page
    property alias cfg_showFavorites: favorites.checked
    property alias cfg_showRecent: recent.checked
    property alias cfg_listView: list.checked
    property var cfg_hiddenApplications: []

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: favorites
            Kirigami.FormData.label: i18n("All apps:")
            text: i18n("Show favorites")
        }
        QQC2.CheckBox {
            id: recent
            text: i18n("Show recently used apps")
        }
        QQC2.CheckBox {
            id: list
            text: i18n("Show as list")
        }
        QQC2.Button {
            Kirigami.FormData.label: i18n("Hidden apps:")
            text: i18n("Show them again")
            icon.name: "view-visible"
            enabled: page.cfg_hiddenApplications.length > 0
            onClicked: page.cfg_hiddenApplications = []
        }
    }
}
