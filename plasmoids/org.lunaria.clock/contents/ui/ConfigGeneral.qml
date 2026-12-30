import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_hourFormat: hours.currentIndex
    property alias cfg_showSeconds: seconds.checked
    property alias cfg_showDate: date.checked
    property alias cfg_dateFormat: format.text
    property alias cfg_showWeather: weather.checked
    property alias cfg_temperatureUnit: unit.currentIndex

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: hours
            Kirigami.FormData.label: i18n("Time:")
            model: [i18n("As in the system's region (%1)", Qt.formatTime(new Date(2000, 0, 1, 15, 30), Qt.locale().timeFormat(Locale.ShortFormat))),
                    i18n("12 hours"), i18n("24 hours")]
        }
        QQC2.CheckBox { id: seconds; text: i18n("Show the seconds in the bar") }
        QQC2.CheckBox { id: date; Kirigami.FormData.label: i18n("Date:"); text: i18n("Show the date in the bar") }
        QQC2.TextField {
            id: format
            enabled: date.checked
            Kirigami.FormData.label: i18n("Date format:")
        }
        QQC2.Label {
            text: i18n("Result: %1", Qt.locale().toString(new Date(), format.text))
            opacity: 0.7
        }
        QQC2.CheckBox { id: weather; Kirigami.FormData.label: i18n("Weather:"); text: i18n("Show it in the panel") }
        QQC2.ComboBox {
            id: unit
            enabled: weather.checked
            Kirigami.FormData.label: i18n("Temperature:")
            model: [i18n("As in the system's region"), i18n("Celsius (°C)"), i18n("Fahrenheit (°F)")]
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Weather data by Open-Meteo.com (CC BY 4.0). The city and the world clocks are chosen in the panel itself.")
        }
    }
}
