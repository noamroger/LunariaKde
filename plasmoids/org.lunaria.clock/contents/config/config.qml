import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.configuration
import org.kde.plasma.workspace.calendar as PlasmaCalendar

ConfigModel {
    id: config

    ConfigCategory {
        name: i18n("General")
        icon: "preferences-system-time"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Calendar")
        icon: "office-calendar"
        source: "ConfigCalendar.qml"
    }

    // the calendar add-ons in use bring their own page (holiday regions...)
    readonly property PlasmaCalendar.EventPluginsManager plugins: PlasmaCalendar.EventPluginsManager {
        Component.onCompleted: populateEnabledPluginsList(Plasmoid.configuration.enabledCalendarPlugins)
    }
    readonly property Instantiator pages: Instantiator {
        model: config.plugins.model
        delegate: ConfigCategory {
            required property var model
            name: model.display
            icon: model.decoration
            source: model.configUi || ""
            // since Plasma 6.6 a page can come from a QML module
            Component.onCompleted: if (model.configModule) {
                configUiModule = model.configModule;
                configUiComponent = model.configComponent;
            }
            visible: Plasmoid.configuration.enabledCalendarPlugins.indexOf(model.pluginId) > -1
        }
        onObjectAdded: (index, object) => config.appendCategory(object)
        onObjectRemoved: (index, object) => config.removeCategory(object)
    }
}
