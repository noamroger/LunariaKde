// The panel: time, weather, timer and world clocks on the left, calendar and
// events on the right.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lunaria"

GlassCard {
    id: view
    property var clock
    shown: clock.expanded
    tintStrength: 0.35
    readonly property real gu: Kirigami.Units.gridUnit

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: view.gu * 0.7

        ColumnLayout {
            Layout.fillHeight: true
            Layout.preferredWidth: view.gu * 17
            Layout.maximumWidth: view.gu * 17
            spacing: view.gu * 0.6

            TimeHeader {
                clock: view.clock
                Layout.fillWidth: true
                Layout.preferredHeight: view.gu * 5.4
            }
            // in its own file, loaded apart: it draws with the parts of the
            // weather widget, and the clock must work without them
            Loader {
                Layout.fillWidth: true
                Layout.preferredHeight: view.gu * 6.2
                active: view.clock.conf.showWeather
                visible: status === Loader.Ready
                Component.onCompleted: setSource("WeatherCard.qml", { clock: view.clock })
            }
            TimerCard {
                clock: view.clock
                Layout.fillWidth: true
                Layout.preferredHeight: view.gu * 6.6
            }
            WorldClocks {
                clock: view.clock
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
        CalendarCard {
            clock: view.clock
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
