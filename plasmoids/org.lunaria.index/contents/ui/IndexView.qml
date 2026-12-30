/*
 * The Index launcher itself, shown in the taskbar popup: search field,
 * category pills, apps (or search results), user bar.
 *
 * Keyboard: the search field keeps the focus, so typing always searches.
 *   arrows, Page Up/Down   move in the apps or results     Enter   open
 *   Ctrl+Tab, Ctrl+Shift+Tab   next, previous category
 *   Menu, Shift+F10        menu of the selected app
 *   Escape                 clear the search, then close
 *   Tab                    to the pills, then the buttons below
 */
import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions
import "lunaria"
import "strings.js" as Strings

FocusScope {
    id: view

    property var library                // Library.qml
    property var plasmoidItem
    property int category: 0

    readonly property bool searching: searchField.text.trim().length > 0
    readonly property bool listMode: Plasmoid.configuration.listView
    readonly property real gu: Kirigami.Units.gridUnit

    readonly property var categories: [tr("All apps"), ...library.categories.map(c => tr(c.name))]
    readonly property var sections: category === 0 ? library.home.map(s => ({ title: s.title ? tr(s.title) : "", entries: s.entries }))
        : [{ title: "", entries: library.categories[category - 1]?.entries ?? [] }]
    onCategoriesChanged: if (category >= categories.length) category = 0

    signal closeRequested()

    implicitWidth: Math.round(gu * 27)
    implicitHeight: Math.round(gu * 31)

    function tr(text) {
        return Strings.tr(text, Qt.locale().name);
    }
    function reset() {
        powerMenu.close();
        searchField.text = "";
        category = 0;
        grid.reset();
        focusSearch();
    }
    function focusSearch() {
        searchField.forceActiveFocus();
    }
    function choose(index) {
        category = index;
        grid.reset();
    }
    function launch(entry) {
        entry.source.trigger(entry.row, "", null);
        closeRequested();
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: view.plasmoidItem
        favoritesModel: view.library.favoritesModel
        mergeResults: true
        runners: ["krunner_services", "krunner_systemsettings", "krunner_sessions",
                  "krunner_powerdevil", "calculator", "unitconverter", "locations",
                  "krunner_recentdocuments", "baloosearch", "krunner_webshortcuts"]
        query: searchField.text.trim()
    }

    KCoreAddons.KUser { id: kuser }
    Sessions.SessionManagement { id: sessionManagement }

    AppMenu {
        id: appMenu
        favorites: view.library.favoritesModel
        tr: view.tr
        onActionTriggered: view.closeRequested()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Math.round(view.gu * 0.55)

        SearchBox {
            id: searchField
            Layout.fillWidth: true
            placeholderText: view.tr("Search anything")
            clearText: view.tr("Clear")
            focus: true
            KeyNavigation.tab: view.searching ? powerButton : pills
            onTextChanged: {
                results.touched = false;
                grid.reset();
            }
            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;
                const page = Math.max(1, Math.floor((view.searching ? results.height / (view.gu * 2) : grid.height / (view.gu * 4.7)) - 1));
                let step = 0;
                event.accepted = true;
                switch (event.key) {
                case Qt.Key_Down: step = 1; break;
                case Qt.Key_Up: step = -1; break;
                case Qt.Key_J: step = ctrl ? 1 : 0; break;
                case Qt.Key_K: step = ctrl ? -1 : 0; break;
                case Qt.Key_PageDown: step = page; break;
                case Qt.Key_PageUp: step = -page; break;
                case Qt.Key_Left:
                case Qt.Key_Right: {
                    const forward = (event.key === Qt.Key_Right) !== (Application.layoutDirection === Qt.RightToLeft);
                    if (!view.searching && grid.current >= 0) {
                        grid.select(Math.max(0, grid.current + (forward ? 1 : -1)));
                        return;
                    }
                    break;
                }
                case Qt.Key_Tab:
                case Qt.Key_Backtab:
                    if (ctrl && !view.searching) {
                        const last = view.categories.length;
                        view.choose((view.category + (event.key === Qt.Key_Tab ? 1 : last - 1)) % last);
                        return;
                    }
                    break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    view.searching ? results.launchCurrent() : grid.launchCurrent();
                    return;
                case Qt.Key_Menu:
                    view.searching ? results.openMenu() : grid.openMenu();
                    return;
                case Qt.Key_F10:
                    if (event.modifiers & Qt.ShiftModifier) {
                        view.searching ? results.openMenu() : grid.openMenu();
                        return;
                    }
                    break;
                case Qt.Key_Escape:
                    if (text.length > 0) {
                        clear();
                    } else {
                        view.closeRequested();
                    }
                    return;
                }
                if (step === 0) {
                    event.accepted = false;
                } else if (view.searching) {
                    results.touched = true;
                    results.move(step);
                } else {
                    grid.moveLines(step);
                }
            }
        }

        CategoryPills {
            id: pills
            visible: !view.searching
            Layout.fillWidth: true
            Layout.preferredHeight: implicitHeight
            model: view.categories
            selected: view.category
            onChosen: index => view.choose(index)
            KeyNavigation.tab: powerButton
            KeyNavigation.backtab: searchField
            KeyNavigation.down: searchField
        }

        AppGrid {
            id: grid
            visible: !view.searching
            Layout.fillWidth: true
            Layout.fillHeight: true
            sections: view.sections
            listMode: view.listMode
            onLaunched: entry => view.launch(entry)
            onMenuRequested: (entry, item, x, y) => appMenu.popup({
                id: entry.id, source: entry.source, row: entry.row, actions: entry.node.model.actionList
            }, item, x, y)
        }

        ResultsView {
            id: results
            visible: view.searching
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
            querying: runnerModel.querying ?? false    // Plasma 6.6 and later
            emptyText: view.tr("No results")
            onLaunched: entry => view.launch(entry)
            onMenuRequested: (entry, item, x, y) => appMenu.popup(entry, item, x, y)
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.rgba(1, 1, 1, 0.16)
        }

        // User and shortcuts
        RowLayout {
            Layout.fillWidth: true
            spacing: Math.round(view.gu * 0.4)

            // user picture, or the first letter of the name in a blue disc
            Rectangle {
                Layout.preferredWidth: Math.round(view.gu * 1.6)
                Layout.preferredHeight: Layout.preferredWidth
                radius: width / 2
                color: Theme.accent
                PC3.Label {
                    anchors.centerIn: parent
                    visible: face.status !== Image.Ready
                    text: (kuser.fullName || kuser.loginName || "?").charAt(0).toUpperCase()
                    color: "#FFFFFF"
                    font.weight: Font.DemiBold
                }
                Kirigami.ShadowedImage {
                    id: face
                    anchors.fill: parent
                    radius: width / 2
                    source: kuser.faceIconUrl
                    sourceSize: Qt.size(width * 2, height * 2)
                    fillMode: Image.PreserveAspectCrop
                    // no "status" before Plasma 6.2
                    visible: String(source).length > 0 && (face.status === undefined || face.status === Image.Ready)
                }
            }
            PC3.Label {
                Layout.fillWidth: true
                text: kuser.fullName || kuser.loginName
                textFormat: Text.PlainText
                font.weight: Font.DemiBold
                color: Theme.glassText
                elide: Text.ElideRight
            }

            component BarButton: PC3.ToolButton {
                display: PC3.AbstractButton.IconOnly
                PC3.ToolTip.text: text
                PC3.ToolTip.visible: hovered && !checked
                PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()
                Keys.onEscapePressed: view.focusSearch()
            }
            BarButton {
                id: powerButton
                icon.name: "system-shutdown-symbolic"
                text: view.tr("Power")
                checked: powerMenu.visible
                KeyNavigation.backtab: view.searching ? searchField : pills
                KeyNavigation.tab: filesButton
                onClicked: powerMenu.visible ? powerMenu.close() : powerMenu.open()

                // Sleep / Log out / Shut down, opening upwards
                PowerMenu {
                    id: powerMenu
                    sessions: sessionManagement
                    tr: view.tr
                    x: powerButton.width - width
                    y: -height - Math.round(view.gu * 0.3)
                    onActionTriggered: view.closeRequested()
                    onClosed: view.focusSearch()
                }
            }
            BarButton {
                id: filesButton
                icon.name: "folder-symbolic"
                text: view.tr("Files")
                KeyNavigation.tab: layoutButton
                onClicked: {
                    view.closeRequested();
                    Qt.openUrlExternally(StandardPaths.writableLocation(StandardPaths.HomeLocation));
                }
            }
            BarButton {
                id: layoutButton
                icon.name: view.listMode ? "view-app-grid-symbolic" : "view-list-details-symbolic"
                text: view.listMode ? view.tr("Show as grid") : view.tr("Show as list")
                KeyNavigation.tab: searchField
                onClicked: Plasmoid.configuration.listView = !Plasmoid.configuration.listView
            }
        }
    }
}
