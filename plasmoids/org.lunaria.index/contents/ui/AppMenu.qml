/*
 * Right click on an app or a search result: favorites, then what Plasma offers
 * for it (its own actions, pin to the bar, recent files, edit, hide...).
 */
import QtQuick
import org.kde.plasma.extras as PlasmaExtras

Item {
    id: root
    property var favorites      // Plasma's favorites model
    property var tr
    property var menu: null
    readonly property bool opened: menu !== null && menu.status === PlasmaExtras.Menu.Open

    signal actionTriggered()

    Component { id: menuComponent; PlasmaExtras.Menu { } }
    Component { id: itemComponent; PlasmaExtras.MenuItem { } }

    function add(properties, action) {
        const item = itemComponent.createObject(menu, properties);
        if (action) {
            item.clicked.connect(action);
        }
        menu.addMenuItem(item);
    }

    // entry: { id, source, row, actions }; x, y: in the coordinates of "item"
    function popup(entry, item, x, y) {
        if (menu) {
            menu.destroy();
        }
        menu = menuComponent.createObject(root, { visualParent: item });

        if (entry.id && favorites) {
            const known = [entry.id, "applications:" + entry.id].find(id => favorites.isFavorite(id));
            if (known) {
                add({ text: tr("Remove from favorites"), icon: "bookmark-remove" }, () => favorites.removeFavorite(known));
            } else {
                add({ text: tr("Add to favorites"), icon: "bookmark-new" }, () => favorites.addFavorite(entry.id));
            }
        }
        let separator = entry.id && favorites;
        for (const action of entry.actions || []) {
            if (action.type === "separator") {
                separator = true;
                continue;
            }
            if (separator && menu.content.length > 0) {
                add({ separator: true });
            }
            separator = false;
            if (action.type === "title") {
                add({ text: action.text, section: true });
                continue;
            }
            add({ text: action.text, icon: action.icon || "" }, () => {
                if (entry.source.trigger(entry.row, action.actionId, action.actionArgument)) {
                    root.actionTriggered();
                }
            });
        }
        if (menu.content.length > 0) {
            menu.open(x, y);
        }
    }
}
