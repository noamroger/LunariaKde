/*
 * The Index launcher itself, shown in the taskbar popup.
 * compact = true shows only the search box and "View all apps".
 */
import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions

FocusScope {
    id: view

    property bool compact: false
    property var appsModel
    property var plasmoidItem
    property int category: 0

    readonly property bool searching: searchField.text.length > 0
    readonly property bool listMode: Plasmoid.configuration.listView
    readonly property real gu: Kirigami.Units.gridUnit
    readonly property real pad: Math.round(gu * 0.6)
    readonly property real cellWidth: Math.round(gu * 5.4)
    readonly property real cellHeight: Math.round(gu * 5.2)
    readonly property int columns: 5

    signal closeRequested()

    implicitWidth: cellWidth * columns + pad * 2
    implicitHeight: compact ? (column.implicitHeight + pad * 2) : Math.round(gu * 28)

    function reset() {
        powerMenu.close();
        searchField.text = "";
        category = 0;
        appsView.currentIndex = -1;
        resultsView.currentIndex = 0;
        focusSearch();
    }
    function focusSearch() {
        searchField.forceActiveFocus();
    }
    function launch(model, index) {
        if (model) {
            model.trigger(index, "", null);
            closeRequested();
        }
    }

    readonly property var currentApps: appsModel && appsModel.count > 0
        ? appsModel.modelForRow(Math.min(category, appsModel.count - 1)) : null

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: view.plasmoidItem
        mergeResults: true
        runners: ["krunner_services", "krunner_systemsettings", "krunner_sessions",
                  "krunner_powerdevil", "calculator", "unitconverter", "locations",
                  "baloosearch", "krunner_webshortcuts"]
        query: searchField.text
    }
    readonly property var results: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null

    KCoreAddons.KUser { id: kuser }
    Sessions.SessionManagement { id: sessionManagement }

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: view.pad
        spacing: Math.round(view.gu * 0.5)

        PlasmaExtras.SearchField {
            id: searchField
            Layout.fillWidth: true
            placeholderText: view.compact ? i18n("Search") : i18n("Search anything")
            focus: true
            onTextChanged: resultsView.currentIndex = 0
            Keys.onEscapePressed: event => {
                if (text.length > 0) {
                    text = "";
                } else {
                    view.closeRequested();
                }
            }
            Keys.onDownPressed: {
                if (view.searching) {
                    resultsView.forceActiveFocus();
                } else if (!view.compact) {
                    appsView.currentIndex = Math.max(appsView.currentIndex, 0);
                    appsView.forceActiveFocus();
                } else {
                    allAppsRow.forceActiveFocus();
                }
            }
            Keys.onReturnPressed: event => {
                if (view.searching) {
                    view.launch(view.results, Math.max(resultsView.currentIndex, 0));
                } else if (view.compact) {
                    view.compact = false;
                }
            }
            Keys.onEnterPressed: event => Keys.returnPressed(event)
        }

        // Index Search: "View all apps" under a thin separator
        Rectangle {
            visible: view.compact && !view.searching
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Kirigami.Theme.textColor
            opacity: 0.12
        }
        ListRow {
            id: allAppsRow
            visible: view.compact && !view.searching
            Layout.fillWidth: true
            iconName: "view-app-grid-symbolic"
            fallbackIcon: "view-grid"
            text: i18n("View all apps")
            onTriggered: {
                view.compact = false;
                view.focusSearch();
            }
            Keys.onUpPressed: view.focusSearch()
            Keys.onReturnPressed: triggered()
        }

        // Category pills
        Flickable {
            id: pills
            visible: !view.compact && !view.searching
            Layout.fillWidth: true
            Layout.preferredHeight: pillRow.height
            contentWidth: pillRow.width
            clip: true
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds

            Row {
                id: pillRow
                spacing: Math.round(view.gu * 0.4)
                Repeater {
                    model: view.appsModel
                    delegate: CategoryPill {
                        required property int index
                        required property var model
                        text: index === 0 ? i18n("All apps") : (model.display || "")
                        selected: view.category === index
                        onClicked: {
                            view.category = index;
                            appsView.currentIndex = -1;
                            appsView.positionViewAtBeginning();
                        }
                    }
                }
            }
            WheelHandler {
                orientation: Qt.Vertical
                onWheel: event => {
                    pills.contentX = Math.max(0, Math.min(pills.contentWidth - pills.width,
                        pills.contentX - event.angleDelta.y));
                }
            }
        }

        // App grid (or list)
        GridView {
            id: appsView
            visible: !view.compact && !view.searching
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: view.currentApps
            cellWidth: view.listMode ? width : view.cellWidth
            cellHeight: view.listMode ? Math.round(view.gu * 2.4) : view.cellHeight
            currentIndex: -1
            keyNavigationEnabled: true
            highlightFollowsCurrentItem: false
            boundsBehavior: Flickable.StopAtBounds
            PC3.ScrollBar.vertical: PC3.ScrollBar { }
            delegate: AppTile {
                listMode: view.listMode
                onTriggered: view.launch(view.currentApps, index)
            }
            Keys.onReturnPressed: view.launch(view.currentApps, currentIndex)
            Keys.onEnterPressed: view.launch(view.currentApps, currentIndex)
            Keys.onUpPressed: event => {
                if (currentIndex < (view.listMode ? 1 : view.columns)) {
                    view.focusSearch();
                } else {
                    event.accepted = false;
                }
            }
            Keys.onEscapePressed: view.closeRequested()
        }

        // Search results
        ListView {
            id: resultsView
            visible: view.searching
            Layout.fillWidth: true
            Layout.fillHeight: !view.compact
            Layout.preferredHeight: view.compact
                ? Math.min(count, 7) * Math.round(view.gu * 2.4) : -1
            clip: true
            model: view.results
            currentIndex: 0
            keyNavigationEnabled: true
            boundsBehavior: Flickable.StopAtBounds
            PC3.ScrollBar.vertical: PC3.ScrollBar { }
            delegate: ListRow {
                required property int index
                required property var model
                width: ListView.view.width
                iconSource: model.decoration
                text: model.display
                subtitle: model.description || ""
                current: ListView.isCurrentItem
                onHoveredChanged: if (hovered) ListView.view.currentIndex = index
                onTriggered: view.launch(view.results, index)
            }
            Keys.onReturnPressed: view.launch(view.results, currentIndex)
            Keys.onEnterPressed: view.launch(view.results, currentIndex)
            Keys.onUpPressed: event => {
                if (currentIndex === 0) {
                    view.focusSearch();
                } else {
                    event.accepted = false;
                }
            }
            Keys.onEscapePressed: view.closeRequested()

            PC3.Label {
                anchors.centerIn: parent
                visible: view.searching && resultsView.count === 0 && !runnerModel.querying
                text: i18n("No results")
                opacity: 0.6
            }
        }

        // User and shortcuts
        RowLayout {
            visible: !view.compact
            Layout.fillWidth: true
            spacing: Math.round(view.gu * 0.4)

            // user picture, or the first letter of the name in a blue disc
            Rectangle {
                Layout.preferredWidth: Math.round(view.gu * 1.6)
                Layout.preferredHeight: Layout.preferredWidth
                radius: width / 2
                color: Kirigami.Theme.highlightColor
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
                    visible: status === Image.Ready
                }
            }
            PC3.Label {
                Layout.fillWidth: true
                text: kuser.loginName
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            PC3.ToolButton {
                id: powerButton
                icon.name: "system-shutdown-symbolic"
                display: PC3.AbstractButton.IconOnly
                text: i18n("Power")
                checked: powerMenu.visible
                PC3.ToolTip.text: text
                PC3.ToolTip.visible: hovered && !powerMenu.visible
                PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
                onClicked: powerMenu.visible ? powerMenu.close() : powerMenu.open()

                // Sleep / Log out / Shut down, opening upwards
                PowerMenu {
                    id: powerMenu
                    sessions: sessionManagement
                    x: powerButton.width - width
                    y: -height - Math.round(view.gu * 0.3)
                    onActionTriggered: view.closeRequested()
                    onClosed: view.focusSearch()
                }
            }
            PC3.ToolButton {
                icon.name: "folder-symbolic"
                display: PC3.AbstractButton.IconOnly
                text: i18n("Files")
                PC3.ToolTip.text: text
                PC3.ToolTip.visible: hovered
                PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
                onClicked: {
                    view.closeRequested();
                    Qt.openUrlExternally(StandardPaths.writableLocation(StandardPaths.HomeLocation));
                }
            }
            PC3.ToolButton {
                icon.name: view.listMode ? "view-app-grid-symbolic" : "view-list-details-symbolic"
                display: PC3.AbstractButton.IconOnly
                text: view.listMode ? i18n("Show as grid") : i18n("Show as list")
                PC3.ToolTip.text: text
                PC3.ToolTip.visible: hovered
                PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
                onClicked: Plasmoid.configuration.listView = !Plasmoid.configuration.listView
            }
        }
    }
}
