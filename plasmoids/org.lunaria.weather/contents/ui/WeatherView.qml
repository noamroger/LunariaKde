// The whole weather view: city list on the left, live sky with the current
// conditions on top, forecast cards below.
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "lunaria"
import "weather.js" as W

Item {
    id: view
    property var w
    readonly property var d: w.now_
    readonly property real gu: Kirigami.Units.gridUnit

    // ---------------------------------------------------------- palette
    readonly property string kind: d ? W.kind(d.code) : "cloudy"
    readonly property bool night: d ? !d.isDay : false
    readonly property var pal: {
        const P = {
            clear:  ["#3A8BF2", "#80B8F6", "#5D93CC", "#C3D3E4", false],
            partly: ["#4A90E8", "#8DBDF2", "#5F8FC2", "#BFD0E2", false],
            cloudy: ["#6A8DB8", "#A8BDD4", "#6683A6", "#B9C6D4", false],
            fog:    ["#8496AA", "#B4BFCB", "#76869A", "#BAC3CD", false],
            rain:   ["#4F6680", "#7B8FA6", "#46586E", "#6E7F93", true],
            snow:   ["#86A1C2", "#C6D3E2", "#7A93B0", "#C9D3DE", false],
            storm:  ["#3A4558", "#5A6476", "#2F3749", "#465064", true]
        };
        let p = night ? ["#27303F", "#435066", "#2F3749", "#3B4457", true] : P[kind];
        if (w.darkScheme && !night) {
            p = p.slice(0, 4).map((c) => Qt.darker(c, 1.45)).concat([true]);
        }
        return { heroTop: p[0], heroBottom: p[1], baseTop: p[2], baseBottom: p[3], darkSky: p[4] };
    }
    readonly property color ink: pal.darkSky ? "white" : "#1b2233"
    readonly property color inkSoft: pal.darkSky ? Qt.rgba(1, 1, 1, 0.6) : Qt.rgba(0.1, 0.13, 0.2, 0.55)

    property string expandedCard: ""
    property bool standby: false
    readonly property bool sidebarShown: Plasmoid.configuration.showSidebar && width > gu * 34

    // ------------------------------------------------------------ frame
    Rectangle {
        anchors.fill: parent
        radius: 22
        color: w.darkScheme ? Qt.rgba(0.16, 0.19, 0.25, 0.75) : Qt.rgba(1, 1, 1, 0.55)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, w.darkScheme ? 0.14 : 0.6)
    }

    Sidebar {
        id: sidebar
        w: view.w
        x: 7; y: 7
        height: parent.height - 14
        width: view.sidebarShown ? Math.min(view.gu * 14, view.width * 0.27) : 0
        visible: width > 1
        opacity: view.sidebarShown ? 1 : 0
        clip: true
        Behavior on width { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.durationLeave; easing.type: Easing.OutCubic } }
        onStandby: view.standby = true
    }

    // -------------------------------------------------------------- main
    Item {
        id: main
        anchors.fill: parent
        anchors.margins: 7
        anchors.leftMargin: sidebar.visible ? sidebar.width + 14 : 7

        Rectangle {
            anchors.fill: parent
            radius: 16
            gradient: Gradient {
                GradientStop { position: 0.3; color: view.pal.baseTop; Behavior on color { ColorAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } } }
                GradientStop { position: 1; color: view.pal.baseBottom; Behavior on color { ColorAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } } }
            }
        }

        // ------------------------------------------------------ hero sky
        Item {
            id: hero
            width: parent.width
            height: view.expandedCard !== "" ? Math.max(view.gu * 11, parent.height * 0.36)
                                             : Math.max(view.gu * 10, parent.height * 0.5)
            Behavior on height { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }

            Item {
                id: heroClip
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: heroMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
                Sky {
                    anchors.fill: parent
                    kind: view.kind
                    night: view.night
                    topColor: view.pal.heroTop
                    bottomColor: view.pal.heroBottom
                    animate: view.visible && !view.standby
                }
            }
            Rectangle {
                id: heroMask
                anchors.fill: parent
                radius: 16
                visible: false
                layer.enabled: true
            }

            // top bar
            PillButtons {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.margins: view.gu * 0.4
                buttons: [
                    { icon: "list-add", action: () => {
                        Plasmoid.configuration.showSidebar = true;
                        sidebar.startAdd();
                    } },
                    { icon: "sidebar-show", action: () => {
                        Plasmoid.configuration.showSidebar = !Plasmoid.configuration.showSidebar;
                    } }
                ]
            }
            QQC2.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: view.gu * 0.75
                text: view.w.city ? view.w.city.name : ""
                color: "white"
                font.pixelSize: view.gu * 1.05
                font.weight: Font.DemiBold
            }
            PillButtons {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: view.gu * 0.4
                buttons: [
                    { icon: "view-refresh", action: () => view.w.refresh() },
                    { icon: "view-fullscreen", action: () => { view.standby = true; } }
                ]
            }

            // current conditions
            ColumnLayout {
                id: now
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: view.gu * 0.9 * Math.min(1, hero.height / (view.gu * 15))
                visible: !!view.d
                spacing: 0
                readonly property real big: Math.min(hero.height * 0.34, view.gu * 7)

                QQC2.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: view.d ? i18n("Feels like %1", W.deg(view.d.feels)) : ""
                    color: "white"
                    font.pixelSize: view.gu * 1.0
                }
                Row {
                    Layout.alignment: Qt.AlignHCenter
                    // keep the number centred: the degree sign hangs on the right
                    leftPadding: degree.width
                    QQC2.Label {
                        text: view.d ? Math.round(view.d.temp) : ""
                        color: "white"
                        font.pixelSize: now.big
                        font.weight: Font.DemiBold
                        lineHeight: 0.9
                    }
                    QQC2.Label {
                        id: degree
                        text: "°"
                        color: Qt.rgba(1, 1, 1, 0.6)
                        font.pixelSize: now.big
                        font.weight: Font.DemiBold
                        lineHeight: 0.9
                    }
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: view.gu * 0.4
                    QQC2.Label {
                        text: view.d ? i18n(W.label(view.d.code, view.d.isDay)) : ""
                        color: "white"
                        font.pixelSize: view.gu * 1.05
                    }
                    WeatherIcon {
                        Layout.preferredWidth: view.gu * 1.4
                        Layout.preferredHeight: Layout.preferredWidth
                        code: view.d ? view.d.code : 0
                        isDay: view.d ? view.d.isDay : true
                    }
                }
            }
            GridLayout {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: view.gu * 1.1
                visible: !!view.d && hero.width > view.gu * 20
                columns: 2
                rowSpacing: view.gu * 0.3
                columnSpacing: view.gu * 0.4
                Kirigami.Icon { source: "go-up"; isMask: true; color: "white"; Layout.preferredWidth: view.gu; Layout.preferredHeight: view.gu }
                QQC2.Label { text: view.d ? W.deg(view.d.high) : ""; color: Qt.rgba(1, 1, 1, 0.75); font.pixelSize: view.gu * 0.85 }
                Kirigami.Icon { source: "go-down"; isMask: true; color: "white"; Layout.preferredWidth: view.gu; Layout.preferredHeight: view.gu }
                QQC2.Label { text: view.d ? W.deg(view.d.low) : ""; color: Qt.rgba(1, 1, 1, 0.75); font.pixelSize: view.gu * 0.85 }
            }

            // waiting for data / no network
            ColumnLayout {
                anchors.centerIn: parent
                visible: !view.d
                spacing: view.gu * 0.5
                readonly property bool failed: (view.w.revision, !!view.w.city && view.w.failed[view.w.key(view.w.city)] === true)
                QQC2.BusyIndicator {
                    Layout.alignment: Qt.AlignHCenter
                    visible: !parent.failed && !!view.w.city
                    running: visible
                }
                QQC2.Label {
                    Layout.alignment: Qt.AlignHCenter
                    visible: parent.failed || !view.w.city
                    text: view.w.city ? i18n("Can't reach Open-Meteo") : i18n("Add a city to see its weather")
                    color: "white"
                    font.pixelSize: view.gu * 1.05
                }
                // Its own colours: Plasma's text is white here, on a button
                // that is white too in light mode
                QQC2.AbstractButton {
                    id: retry
                    Layout.alignment: Qt.AlignHCenter
                    visible: parent.failed
                    text: i18n("Try again")
                    hoverEnabled: true
                    leftPadding: view.gu * 0.8
                    rightPadding: view.gu
                    topPadding: view.gu * 0.4
                    bottomPadding: topPadding
                    background: Rectangle {
                        radius: height / 2
                        color: Qt.rgba(1, 1, 1, 0.92)
                        border.width: retry.visualFocus ? 2 : 0
                        border.color: Theme.accent
                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: Theme.ink
                            opacity: retry.pressed ? 0.12 : retry.hovered ? 0.06 : 0
                        }
                    }
                    contentItem: RowLayout {
                        spacing: view.gu * 0.35
                        Kirigami.Icon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Kirigami.Units.iconSizes.small
                            source: "view-refresh"
                            isMask: true
                            color: Theme.ink
                        }
                        QQC2.Label { text: retry.text; color: Theme.ink }
                    }
                    onClicked: view.w.refresh()
                }
            }
        }

        // handle under the sky
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: hero.bottom
            anchors.topMargin: view.gu * 0.35
            width: view.gu * 2.4; height: 4; radius: 2
            color: Qt.rgba(1, 1, 1, 0.45)
        }

        // ---------------------------------------------------- forecast
        RowLayout {
            id: cards
            anchors.top: hero.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: view.gu * 0.8
            anchors.topMargin: view.gu * 1.1
            spacing: view.gu * 0.7
            visible: !!view.d
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }

            DailyCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 10
                visible: view.expandedCard === "" || view.expandedCard === "daily"
                d: view.d
                darkSky: view.pal.darkSky
                ink: view.ink
                inkSoft: view.inkSoft
                expanded: view.expandedCard === "daily"
                onToggle: view.expandedCard = expanded ? "" : "daily"
            }
            HourlyCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 10
                visible: (view.expandedCard === "" && main.width > view.gu * 24) || view.expandedCard === "hourly"
                d: view.d
                now: view.w.now
                darkSky: view.pal.darkSky
                ink: view.ink
                inkSoft: view.inkSoft
                expanded: view.expandedCard === "hourly"
                onToggle: view.expandedCard = expanded ? "" : "hourly"
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 5
                Layout.maximumWidth: view.gu * 9
                visible: view.expandedCard === "" && main.width > view.gu * 34
                spacing: view.gu * 0.7
                SunCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    rise: true
                    d: view.d
                    now: view.w.now
                    darkSky: view.pal.darkSky
                    ink: view.ink
                    inkSoft: view.inkSoft
                }
                SunCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    rise: false
                    d: view.d
                    now: view.w.now
                    darkSky: view.pal.darkSky
                    ink: view.ink
                    inkSoft: view.inkSoft
                }
            }
        }
    }

    // ----------------------------------------------------------- standby
    Standby {
        anchors.fill: parent
        w: view.w
        pal: view.pal
        kind: view.kind
        night: view.night
        shown: view.standby
        onClose: view.standby = false
    }
}
