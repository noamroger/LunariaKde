// For the widgets of the bar that light up their own button while their popup is
// open. Plasma also draws a tile behind the whole widget: with both, there are
// two backgrounds, and the tile is not centred on the button.
import QtQuick

Item {
    id: own
    property bool expanded: false
    // The tile belongs to Plasma's CompactApplet, one of our parents.
    onExpandedChanged: {
        for (let item = own.parent; expanded && item; item = item.parent) {
            if (item.expandedFeedback !== undefined) {
                if (item.expandedFeedback) item.expandedFeedback.visible = false;
                return;
            }
        }
    }
}
