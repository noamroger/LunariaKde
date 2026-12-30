import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property alias cfg_showWeekNumbers: weeks.checked
    property int cfg_firstDayOfWeek
    property var cfg_enabledCalendarPlugins: []

    PlasmaCalendar.EventPluginsManager {
        id: plugins
        Component.onCompleted: populateEnabledPluginsList(Plasmoid.configuration.enabledCalendarPlugins)
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: first
            readonly property var values: [-1, 1, 0, 6, 5]
            Kirigami.FormData.label: i18n("First day of the week:")
            model: values.map((d) => d < 0 ? i18n("As in the system's region") : Qt.locale().dayName(d))
            currentIndex: values.indexOf(page.cfg_firstDayOfWeek)
            onActivated: (index) => page.cfg_firstDayOfWeek = values[index]
        }
        QQC2.CheckBox { id: weeks; text: i18n("Show the week numbers") }
        ColumnLayout {
            Kirigami.FormData.label: i18n("Show events from:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            Repeater {
                model: plugins.model
                QQC2.CheckBox {
                    required property var model
                    text: model.display
                    checked: model.checked
                    onToggled: {
                        model.checked = checked;
                        page.cfg_enabledCalendarPlugins = plugins.enabledPlugins;
                    }
                }
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Install the kdepim-addons package to see the events of Merkuro and Kontact. Choose the region of the holidays on their own page, on the left.")
        }
    }
}
