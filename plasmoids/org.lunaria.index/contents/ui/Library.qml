/*
 * Everything the launcher can show, from Plasma's own models: all apps, the
 * LunariaOS categories, favorites (shared with Plasma's other launchers) and
 * recently used apps.
 */
import QtQuick
import QtQml
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import "categories.js" as Categories

Item {
    id: library

    property var plasmoidItem
    property int maxRecent: 5

    readonly property alias favoritesModel: rootModel.favoritesModel

    // [{ name, entries }], without the empty categories
    property var categories: []
    // the first page: [{ title, entries }]
    readonly property var home: {
        const all = rootModel.count > 0 ? allApps.entries : [];
        const sections = [];
        // the favorite "web browser" can be an app that is there under its own name
        const favorites = !Plasmoid.configuration.showFavorites ? []
            : favoriteApps.entries.filter((app, i, list) => list.findIndex(other => other.name === app.name) === i);
        const known = favorites.map(app => app.id);
        const recent = Plasmoid.configuration.showRecent
            ? recentApps.entries.filter(app => app.id && !known.includes(app.id)).slice(0, maxRecent) : [];
        if (favorites.length > 0) {
            sections.push({ title: QT_TR_NOOP("Favorites"), entries: favorites });
        }
        if (recent.length > 0) {
            sections.push({ title: QT_TR_NOOP("Recent"), entries: recent });
        }
        sections.push({ title: sections.length > 0 ? QT_TR_NOOP("All apps") : "", entries: all });
        return sections;
    }

    Kicker.RootModel {
        id: rootModel
        appletInterface: library.plasmoidItem
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        appNameFormat: 0
        Component.onCompleted: {
            favoritesModel.initForClient("org.lunaria.index.favorites.instance-" + Plasmoid.id);
            refresh();
        }
    }

    // Favorites belong to the user, not to this widget: when Plasma has some
    // already, take them as they are
    Timer {
        running: !Plasmoid.configuration.favoritesReady
        interval: 2000
        onTriggered: {
            if (rootModel.favoritesModel.count === 0) {
                rootModel.favoritesModel.portOldFavorites(Plasmoid.configuration.favorites);
            }
            Plasmoid.configuration.favoritesReady = true;
        }
    }

    AppList { id: favoriteApps; model: rootModel.favoritesModel }
    AppList {
        id: recentApps
        model: Kicker.RecentUsageModel {
            shownItems: Kicker.RecentUsageModel.OnlyApps
            ordering: 0
        }
    }

    // One AppList per menu. The first row of the root model is "All apps".
    AppList { id: allApps; model: rootModel.count > 0 ? rootModel.modelForRow(0) : null }
    Instantiator {
        id: menus
        model: rootModel
        delegate: AppList {
            required property int index
            required property var decoration
            readonly property string menuIcon: String(decoration)
            model: index > 0 ? rootModel.modelForRow(index) : null
            onEntriesChanged: Qt.callLater(library.sortByCategory)
        }
        onObjectRemoved: Qt.callLater(library.sortByCategory)
    }
    Connections {
        target: rootModel
        function onRefreshed() { allApps.model = rootModel.count > 0 ? rootModel.modelForRow(0) : null; }
    }
    // hidden apps shown again from the settings: Plasma reads the list only here
    Connections {
        target: Plasmoid.configuration
        function onHiddenApplicationsChanged() { Qt.callLater(rootModel.refresh); }
    }

    function sortByCategory() {
        const found = {};
        for (let i = 0; i < menus.count; ++i) {
            const menu = menus.objectAt(i);
            for (const app of menu ? menu.entries : []) {
                const name = Categories.ofApp(menu.menuIcon, app.id + " " + app.name);
                found[name] = found[name] || new Map();
                found[name].set(app.id, app);       // an app can be in two menus
            }
        }
        categories = Categories.order.filter(name => found[name]).map(name => ({
            name: name,
            entries: [...found[name].values()].sort((a, b) => a.name.localeCompare(b.name))
        }));
    }
}
