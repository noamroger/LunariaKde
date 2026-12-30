// "3 more": on top of the stack when notifications wait for their turn.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import "../lunaria"

PlasmaCore.Dialog {
    id: pill
    property int count: 0
    signal clicked()
    type: PlasmaCore.Dialog.Notification
    location: PlasmaCore.Types.Floating
    flags: Qt.WindowDoesNotAcceptFocus
    hideOnWindowDeactivate: false
    visible: false
    function moveTo(x, y) { pill.x = x; pill.y = y; }

    mainItem: PlasmaComponents.Label {
        text: i18np("%1 more notification", "%1 more notifications", pill.count)
        textFormat: Text.PlainText
        color: Theme.glassText
        renderType: Text.QtRendering
        horizontalAlignment: Text.AlignHCenter
        width: implicitWidth + Kirigami.Units.largeSpacing * 2
        height: implicitHeight
        Accessible.role: Accessible.Button
        Accessible.name: text
        Accessible.onPressAction: pill.clicked()
        TapHandler { onTapped: pill.clicked() }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
}
