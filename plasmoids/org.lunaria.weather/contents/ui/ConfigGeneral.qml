import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_fahrenheit: fahrenheit.checked
    property alias cfg_refreshMinutes: refresh.value
    property alias cfg_showSidebar: sidebar.checked

    Kirigami.FormLayout {
        QQC2.RadioButton {
            Kirigami.FormData.label: i18n("Temperature:")
            text: i18n("Celsius (°C)")
            checked: !fahrenheit.checked
        }
        QQC2.RadioButton {
            id: fahrenheit
            text: i18n("Fahrenheit (°F)")
        }
        QQC2.SpinBox {
            id: refresh
            Kirigami.FormData.label: i18n("Update every:")
            from: 5; to: 180; stepSize: 5
            textFromValue: (v) => i18np("%1 minute", "%1 minutes", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.CheckBox {
            id: sidebar
            Kirigami.FormData.label: i18n("Layout:")
            text: i18n("Show the city list")
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Weather data by Open-Meteo.com (CC BY 4.0). Add and remove cities from the widget itself.")
        }
    }
}
