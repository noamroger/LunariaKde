// Background of a search field on glass: a light veil with a thin rim, as in
// the LunariaOS launcher. No accent ring: the field always has the focus.
import QtQuick

Rectangle {
    implicitHeight: 38
    radius: Theme.radiusCard
    color: Qt.rgba(1, 1, 1, 0.13)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.10)
}
