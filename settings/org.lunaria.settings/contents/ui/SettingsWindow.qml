// The window: pages on the left, the current one on the right, and a strip at
// the bottom when Plasma has to restart.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "lunaria"

Rectangle {
    id: view
    Look {
        id: theme
        accent: backend.state.accentHex || Theme.accent
        accentFill: backend.state.accentFill || "#2F6BEE"
    }
    Backend { id: backend }
    color: theme.window

    readonly property var pages: [
        { title: i18n("Appearance"), icon: "preferences-desktop-theme-global-symbolic", file: "AppearancePage.qml" },
        { title: i18n("Bar"), icon: "configure-toolbars-symbolic", file: "BarPage.qml" },
        { title: i18n("Windows and motion"), icon: "window-duplicate-symbolic", file: "WindowsPage.qml" },
        { title: i18n("Lock and login"), icon: "lock-symbolic", file: "SessionPage.qml" },
        { title: i18n("Updates"), icon: "view-refresh-symbolic", file: "UpdatesPage.qml" }
    ]
    property int page: 0

    // KWin places the window before it has its size. Wayland ignores this.
    // The size is set too, before the window shows: it would open tiny, then
    // grow during KWin's opening animation, which leaves marks on the desktop.
    readonly property var frame: Window.window
    onFrameChanged: place()
    Timer { interval: 60; running: true; onTriggered: view.place() }
    function place() {
        const w = frame;
        if (!w) return;
        w.width = Math.max(w.width, Kirigami.Units.gridUnit * 48);
        w.height = Math.max(w.height, Kirigami.Units.gridUnit * 34);
        w.x = Screen.virtualX + Math.round((Screen.width - w.width) / 2);
        w.y = Screen.virtualY + Math.round((Screen.height - w.height) * 0.4);
    }

    RowLayout {
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: strip.top }
        spacing: 0

        // ------------------------------------------------ pages
        ColumnLayout {
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 12.5
            Layout.margins: Kirigami.Units.largeSpacing * 1.5
            spacing: 4

            RowLayout {
                Layout.margins: Kirigami.Units.largeSpacing
                Layout.bottomMargin: Kirigami.Units.largeSpacing * 2
                spacing: Kirigami.Units.largeSpacing
                Rectangle {
                    implicitWidth: 34
                    implicitHeight: 34
                    radius: 11
                    color: "#0E1923"
                    Kirigami.Icon { anchors.centerIn: parent; width: 20; height: 20; source: "lunaria-start" }
                }
                Column {
                    Text { text: "Lunaria"; color: theme.text; font.pointSize: Kirigami.Theme.defaultFont.pointSize + 3; font.weight: Font.DemiBold }
                    Text { text: backend.state.version || ""; color: theme.muted; font.pointSize: Kirigami.Theme.defaultFont.pointSize - 1 }
                }
            }
            Repeater {
                model: view.pages
                Rectangle {
                    id: entry
                    required property var modelData
                    required property int index
                    readonly property bool current: view.page === index
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: 11
                    color: current ? Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, theme.dark ? 0.26 : 0.15)
                                   : hover.containsMouse ? theme.hover : "transparent"
                    activeFocusOnTab: true
                    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.title
                    Accessible.onPressAction: view.page = index
                    Keys.onSpacePressed: view.page = index
                    Keys.onReturnPressed: view.page = index
                    FocusRing { look: theme; target: entry }
                    RowLayout {
                        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                        spacing: Kirigami.Units.largeSpacing
                        Kirigami.Icon {
                            implicitWidth: 18
                            implicitHeight: 18
                            source: entry.modelData.icon
                            color: theme.text
                            isMask: true
                        }
                        Text {
                            Layout.fillWidth: true
                            text: entry.modelData.title
                            elide: Text.ElideRight
                            color: theme.text
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize
                            font.weight: entry.current ? Font.DemiBold : Font.Normal
                        }
                    }
                    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: view.page = entry.index }
                }
            }
            Item { Layout.fillHeight: true }
        }

        // ------------------------------------------------ current page
        QQC2.ScrollView {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

            Flickable {
                id: flick
                contentHeight: content.height + Kirigami.Units.gridUnit * 3
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: content
                    y: Kirigami.Units.gridUnit * 1.4
                    x: Math.max(Kirigami.Units.largeSpacing, (flick.width - width) / 2)
                    width: Math.min(flick.width - Kirigami.Units.gridUnit * 2.4, Kirigami.Units.gridUnit * 40)
                    spacing: Kirigami.Units.gridUnit

                    Text {
                        text: view.pages[view.page].title
                        color: theme.text
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 9
                        font.weight: Font.DemiBold
                        Accessible.role: Accessible.Heading
                    }
                    Text {
                        visible: backend.failed
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: theme.text
                        text: i18n("The Lunaria folder was not found. Install Lunaria again to repair this window: your choices are kept.")
                    }
                    Loader {
                        id: loader
                        Layout.fillWidth: true
                        active: backend.ready
                        readonly property string file: active ? view.pages[view.page].file : ""
                        onFileChanged: if (file) setSource(file, { look: theme, settings: backend })
                        onLoaded: { flick.contentY = 0; appear.restart(); }
                        NumberAnimation { id: appear; target: loader; property: "opacity"; from: 0; to: 1; duration: Theme.durationLeave }
                    }
                }
            }
        }
    }

    // ---------------------------------------------------- strip
    Rectangle {
        id: strip
        readonly property bool shown: backend.restartNeeded || backend.error !== ""
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: shown ? 58 : 0
        clip: true
        color: theme.card
        Behavior on height { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
        Rectangle { width: parent.width; height: 1; color: theme.line }
        RowLayout {
            anchors { fill: parent; leftMargin: Kirigami.Units.gridUnit * 1.2; rightMargin: Kirigami.Units.gridUnit * 1.2 }
            spacing: Kirigami.Units.largeSpacing
            Text {
                Layout.fillWidth: true
                color: theme.text
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: backend.error !== "" ? backend.error
                    : i18n("Restart the bar to see this change everywhere. Your windows stay open.")
            }
            PillButton {
                visible: backend.restartNeeded
                enabled: !backend.busy
                look: theme
                primary: true
                text: backend.running === "restart" ? i18n("Restarting…") : i18n("Restart the bar")
                onClicked: backend.restart()
            }
        }
    }
}
