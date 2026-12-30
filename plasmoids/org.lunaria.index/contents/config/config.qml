import QtQuick
import org.kde.plasma.configuration
import "../ui/strings.js" as Strings

ConfigModel {
    ConfigCategory {
        name: Strings.tr("General", Qt.locale().name)
        icon: "configure"
        source: "ConfigGeneral.qml"
    }
}
