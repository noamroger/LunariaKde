/*
 * KRunner's search field and buttons are compiled into KRunner. This item, that
 * lunaria-krunner.sh adds to the results list, gives them the look of Index:
 * wide glass field first, quiet buttons after it.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lunaria"

Item {
    id: bar
    property var results: null  // the ListView
    readonly property var field: results?.queryField ?? null    // Plasma 6.3 and later give it

    readonly property real gu: Kirigami.Units.gridUnit

    visible: false
    onFieldChanged: Qt.callLater(apply)
    Component.onCompleted: results.highlight = null     // the rows draw their own

    Component { id: background; FieldBackground { z: -2 } }

    function apply() {
        const line = field ? field.parent : null;
        if (!line || field.background instanceof FieldBackground) {
            return;
        }
        field.background = background.createObject(field);
        field.implicitHeight = Math.round(gu * 2.1);
        field.leftPadding = Math.round(gu * 2.1);
        field.Layout.minimumWidth = Math.round(gu * 28);
        field.Layout.maximumWidth = Math.round(gu * 40);
        field.Layout.fillWidth = true;

        for (const button of [...line.children]) {
            if (button === field || button.icon === undefined) {
                continue;
            }
            button.opacity = Qt.binding(() => button.hovered || button.checked || button.activeFocus ? 1 : 0.6);
            if (button.icon.name === "configure") {     // on the left before 6.7
                button.parent = null;
                button.parent = line;
            }
        }
    }
}
