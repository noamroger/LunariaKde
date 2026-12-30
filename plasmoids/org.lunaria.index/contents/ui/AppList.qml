/*
 * Turns one of Plasma's app models into a plain list, so that several of them
 * can be mixed in the same grid. Each entry:
 *   id, name, description, icon   what to show
 *   source, row                   source.trigger(row, "", null) starts the app
 *   node                          node.model has the other roles (actionList)
 */
import QtQuick
import QtQml

Instantiator {
    id: list
    property var entries: []

    function bareId(id) {
        return String(id || "").replace(/^applications:/, "");
    }
    function collect() {
        const all = [];
        for (let i = 0; i < count; ++i) {
            const node = objectAt(i);
            if (!node || node.model.isSeparator || node.model.isParent || !node.model.display) {
                continue;
            }
            all.push({ id: bareId(node.model.favoriteId), name: node.model.display,
                       description: node.model.description || "", icon: node.model.decoration,
                       source: list.model, row: node.index, node: node });
        }
        entries = all;
    }

    delegate: QtObject {
        required property int index
        required property var model
        // an app was renamed, or its place changed
        readonly property string signature: index + (model.display || "") + (model.favoriteId || "")
        onSignatureChanged: Qt.callLater(list.collect)
    }
    onObjectAdded: Qt.callLater(collect)
    onObjectRemoved: Qt.callLater(collect)
}
