// Clipboard history as cards: click to copy again, bin to forget.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lunaria"

Page {
    id: page
    title: i18n("Clipboard")

    required property var history

    actions: TextButton {
        visible: page.history.count > 0
        icon: "edit-delete-symbolic"
        text: i18n("Clear all")
        onClicked: page.history.clearHistory()
    }
    CardList {
        visible: count > 0
        model: page.history
        delegate: ListRow {
            id: row
            required property var model
            required property int index
            readonly property bool image: model.type === 4
            width: ListView.view.width
            title: image ? i18n("Image") : String(model.display).trim().replace(/\s+/g, " ").slice(0, 200)
            detail: image && model.imageSize ? i18n("%1 × %2", model.imageSize.width, model.imageSize.height) : ""
            icon: image ? "image-x-generic-symbolic" : ""
            selected: index === 0
            onClicked: {
                const owner = page;   // moving the entry destroys this row
                page.history.moveToTop(model.uuid);
                owner.closeRequested();
            }
            IconButton {
                icon: "edit-delete-symbolic"
                label: i18n("Remove")
                flat: true
                implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.6)
                onClicked: page.history.remove(row.model.uuid)
            }
        }
    }
    EmptyNote {
        visible: page.history.count === 0
        icon: "edit-paste-symbolic"
        text: i18n("What you copy appears here")
    }
}
