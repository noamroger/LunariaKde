// Settings of the Index launcher
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import "strings.js" as Strings

KCM.SimpleKCM {
    id: page
    property alias cfg_showFavorites: favorites.checked
    property alias cfg_showRecent: recent.checked
    property alias cfg_listView: list.checked
    property var cfg_hiddenApplications: []

    function tr(text) { return Strings.tr(text, Qt.locale().name); }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: favorites
            Kirigami.FormData.label: page.tr("All apps") + ":"
            text: page.tr("Show favorites")
        }
        QQC2.CheckBox {
            id: recent
            text: page.tr("Show recently used apps")
        }
        QQC2.CheckBox {
            id: list
            text: page.tr("Show as list")
        }
        QQC2.Button {
            Kirigami.FormData.label: page.tr("Hidden apps") + ":"
            text: page.tr("Show them again")
            icon.name: "view-visible"
            enabled: page.cfg_hiddenApplications.length > 0
            onClicked: page.cfg_hiddenApplications = []
        }
    }
}
