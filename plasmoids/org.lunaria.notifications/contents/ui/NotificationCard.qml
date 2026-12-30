// The content of a notification, the same on the desktop and in the center:
// icon, title, time, text, picture, progress, buttons and quick reply.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.notificationmanager as NotificationManager
import "lunaria"
import "service"

Item {
    id: card
    // the row of the notification model, the model, and the index of the row
    required property var n
    required property var manager
    required property var modelIndex
    property bool history: false        // in the center: compact, no time left
    property bool showApp: true         // the group header already names the app
    property real timeLeft: -1          // 1 to 0, drawn around the close button
    property int bodyLines: 5
    signal focusWanted()                // a reply needs the keyboard
    signal hideRequested()

    readonly property bool job: n.type === NotificationManager.Notifications.JobType
    readonly property bool stopped: n.jobState === NotificationManager.Notifications.JobStateStopped
    readonly property bool suspended: n.jobState === NotificationManager.Notifications.JobStateSuspended
    readonly property bool failed: job && stopped && n.jobError > 0
    readonly property var details: n.jobDetails || null
    readonly property bool critical: n.urgency === NotificationManager.Notifications.CriticalUrgency
    // while the user is doing something with it, it must not go away
    readonly property bool busy: (replying && replyField.text !== "") || dragArea.drag.active
        || (replying && card.Window.active)
    property bool replying: false

    readonly property string title: n.summary || n.applicationName || ""
    readonly property string body: n.body || (details ? details.text : "") || ""
    readonly property string app: n.originName ? i18nc("app name, device or account", "%1 · %2", n.applicationName, n.originName)
                                               : (n.applicationName || "")
    readonly property date when: n.updated && !isNaN(n.updated) ? n.updated : n.created
    readonly property var picture: n.image || undefined
    readonly property string iconName: n.iconName || ""
    readonly property string appIcon: n.applicationIconName || ""

    implicitWidth: Kirigami.Units.gridUnit * 20
    implicitHeight: layout.implicitHeight

    Accessible.role: Accessible.Notification
    Accessible.name: title
    Accessible.description: n.accessibleDescription || body.replace(/<[^>]*>/g, " ")

    // --------------------------------------------------------------- actions
    readonly property int after: n.resident ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close
    readonly property bool clickable: !!n.hasDefaultAction || Service.canActivate(n.desktopEntry)
    function open() {
        if (n.hasDefaultAction) {
            manager.invokeDefaultAction(modelIndex, after);
        } else if (Service.activateApp(n.desktopEntry) && !n.resident && !job) {
            manager.close(modelIndex);
        }
    }
    function act(name) {
        if (name === "inline-reply") {
            replying = true;
            focusWanted();
            replyField.forceActiveFocus();
        } else {
            manager.invokeAction(modelIndex, name, after);
        }
    }
    function sendReply() {
        if (replyField.text !== "") {
            manager.reply(modelIndex, replyField.text, after);
            replyField.text = "";
            replying = false;
        }
    }
    function openUrl(url) {
        Qt.openUrlExternally(url);
        if (!history) {
            hideRequested();
        }
    }
    function close() {
        // closing a running job would not stop it: it goes to the center
        if (job && !stopped) {
            n.dismissed = true;
        } else {
            manager.close(modelIndex);
        }
    }
    readonly property var buttons: {
        const list = [];
        const names = n.actionNames || [], labels = n.actionLabels || [];
        if (n.hasReplyAction) {
            list.push({ name: "inline-reply", label: n.replyActionLabel || i18nc("answer a message", "Reply") });
        }
        for (let i = 0; i < names.length; ++i) {
            list.push({ name: names[i], label: labels[i] || names[i] });
        }
        return list;
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        enabled: card.clickable
        onTapped: card.open()
    }
    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: card.close()
    }
    HoverHandler {
        id: hover
        cursorShape: card.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    RowLayout {
        id: layout
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.4

        // ------------------------------------------------------------- icon
        Item {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: Kirigami.Units.smallSpacing / 2
            Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.2)
            Layout.preferredHeight: Layout.preferredWidth

            Kirigami.Icon {
                id: mainIcon
                anchors.fill: parent
                source: card.picture || card.iconName || card.appIcon || "preferences-desktop-notification-bell"
                animated: false
                // a photo or cover gets round corners, icons keep their shape
                layer.enabled: !!card.picture
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: iconMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
            }
            Item {
                id: iconMask
                anchors.fill: mainIcon
                layer.enabled: true
                visible: false
                Rectangle { anchors.fill: parent; radius: Theme.radiusItem; color: "black" }
            }
            // who sent it, when the icon is something else
            Kirigami.Icon {
                visible: !!card.picture && card.appIcon !== ""
                source: card.appIcon
                width: Math.round(parent.width * 0.5); height: width
                x: -Math.round(width * 0.25); y: parent.height - height * 0.8
            }
            Rectangle {   // urgent
                visible: card.critical || card.failed
                width: Math.round(parent.width * 0.32); height: width; radius: width / 2
                x: parent.width - width * 0.8; y: -height * 0.2
                color: Theme.negative
                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    text: "!"
                    color: Theme.glassText
                    font.weight: Font.Bold
                    font.pixelSize: Math.round(parent.height * 0.8)
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            // -------------------------------------------------- title, time
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing * 1.5
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: card.title
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    color: Theme.glassText
                    renderType: Text.QtRendering   // native white text gets colour fringes on see-through Wayland windows
                    font.weight: Font.DemiBold
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignTop
                    text: isNaN(card.when) ? "" : card.when.toDateString() === Service.now.toDateString()
                        ? Qt.formatTime(card.when, Service.timeFormat)
                        : Qt.formatDate(card.when, Qt.locale().dateFormat(Locale.ShortFormat))
                    color: Qt.rgba(1, 1, 1, 0.62)
                }
                CloseButton {
                    Layout.alignment: Qt.AlignTop
                    remaining: card.timeLeft
                    highlighted: hover.hovered
                    label: card.job && !card.stopped ? i18n("Hide") : i18n("Close")
                    onClicked: card.close()
                }
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: card.showApp && card.app !== "" && card.app !== card.title
                text: card.app
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Qt.rgba(1, 1, 1, 0.62)
                font: Kirigami.Theme.smallFont
            }

            // --------------------------------------------------------- text
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.body
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: card.bodyLines
                lineHeight: 1.1
                color: Qt.rgba(1, 1, 1, 0.86)
                linkColor: Theme.accentHover
                onLinkActivated: link => card.openUrl(link)
                HoverHandler { enabled: parent.hoveredLink !== ""; cursorShape: Qt.PointingHandCursor }
            }

            // ----------------------------------- picture (screenshot, photo)
            Item {
                id: preview
                readonly property var url: card.n.urls && card.n.urls.length > 0 ? card.n.urls[0] : ""
                readonly property bool isPicture: /^file:.*\.(png|jpe?g|webp|gif|bmp|avif|jxl)$/i.test(url.toString())
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * (card.history ? 5 : 7))
                visible: isPicture && picture.status !== Image.Error
                Image {
                    id: picture
                    anchors.fill: parent
                    source: preview.isPicture ? preview.url : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false      // the same file name can hold a new picture
                    sourceSize.width: Kirigami.Units.gridUnit * 40
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: pictureMask
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                    }
                }
                Item {
                    id: pictureMask
                    anchors.fill: picture
                    layer.enabled: true
                    visible: false
                    Rectangle { anchors.fill: parent; radius: Theme.radiusCard; color: "black" }
                }
                // click to open, or drag the file into an app
                Item {
                    id: dragged
                    Drag.active: dragArea.drag.active
                    Drag.dragType: Drag.Automatic
                    Drag.supportedActions: Qt.CopyAction
                    Drag.mimeData: ({ "text/uri-list": (card.n.urls || []).join("\r\n") })
                }
                MouseArea {
                    id: dragArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    drag.target: dragged
                    onClicked: card.openUrl(preview.url)
                    onPressed: picture.grabToImage(result => dragged.Drag.imageSource = result.url,
                                                   Qt.size(width / 2, height / 2))
                }
            }

            // ----------------------------------------------------- progress
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: card.job && !card.stopped
                spacing: Kirigami.Units.largeSpacing
                Rectangle {
                    id: track
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Qt.rgba(1, 1, 1, 0.16)
                    readonly property bool known: card.n.percentage > 0
                    clip: true
                    Rectangle {
                        id: bar
                        height: parent.height
                        radius: parent.radius
                        color: card.suspended ? Qt.rgba(1, 1, 1, 0.5) : Theme.accent
                        width: track.known ? Math.max(height, track.width * card.n.percentage / 100) : track.width * 0.3
                        Behavior on width { enabled: track.known; NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
                        // unknown amount: it goes back and forth
                        SequentialAnimation on x {
                            running: card.job && !card.stopped && !card.suspended && !track.known && card.visible
                                     && !Theme.still
                            loops: Animation.Infinite
                            onRunningChanged: if (!running) bar.x = 0
                            NumberAnimation { from: 0; to: track.width * 0.7; duration: Theme.durationLoop; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: track.width * 0.7; to: 0; duration: Theme.durationLoop; easing.type: Easing.InOutQuad }
                        }
                    }
                }
                PlasmaComponents.Label {
                    visible: track.known
                    text: i18n("%1%", card.n.percentage)
                    color: Qt.rgba(1, 1, 1, 0.8)
                    font.features: ({ "tnum": 1 })
                }
                CardButton {
                    visible: !!card.n.suspendable
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.4)
                    iconName: card.suspended ? "media-playback-start-symbolic" : "media-playback-pause-symbolic"
                    label: card.suspended ? i18n("Resume") : i18n("Pause")
                    onClicked: card.suspended ? card.manager.resumeJob(card.modelIndex) : card.manager.suspendJob(card.modelIndex)
                }
                CardButton {
                    visible: !!card.n.killable
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.4)
                    iconName: "window-close-symbolic"
                    label: i18n("Cancel")
                    onClicked: card.manager.killJob(card.modelIndex)
                }
            }

            // ------------------------------------------------------ buttons
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing * 1.5
                visible: !card.replying && (card.buttons.length > 0 || resultButton.visible)
                Repeater {
                    model: card.buttons
                    CardButton {
                        required property var modelData
                        required property int index
                        width: Math.min(implicitWidth, layout.width * 0.8)
                        text: modelData.label
                        primary: index === 0
                        onClicked: card.act(modelData.name)
                    }
                }
                CardButton {   // what a finished copy or download produced
                    id: resultButton
                    readonly property string url: card.job && card.stopped && !card.failed && card.details
                        ? card.details.effectiveDestUrl.toString() : ""
                    visible: url !== ""
                    primary: true
                    text: card.details && card.details.totalFiles === 1 ? i18n("Open") : i18n("Open folder")
                    onClicked: card.openUrl(url)
                }
            }

            // -------------------------------------------------- quick reply
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: card.replying
                spacing: Kirigami.Units.smallSpacing * 1.5
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.8)
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.10)
                    border.width: replyField.activeFocus ? 2 : 1
                    border.color: replyField.activeFocus ? Theme.accent : Qt.rgba(1, 1, 1, 0.22)
                    TextInput {
                        id: replyField
                        anchors.fill: parent
                        anchors.leftMargin: parent.radius * 0.8
                        anchors.rightMargin: parent.radius * 0.8
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        color: Theme.glassText
                        renderType: TextInput.QtRendering
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.glassText
                        selectByMouse: true
                        font: Kirigami.Theme.defaultFont
                        Accessible.name: placeholder.text
                        onAccepted: card.sendReply()
                        Keys.onEscapePressed: { text = ""; card.replying = false; }
                    }
                    PlasmaComponents.Label {
                        id: placeholder
                        anchors.fill: replyField
                        verticalAlignment: Text.AlignVCenter
                        visible: replyField.text === "" && replyField.preeditText === ""
                        text: card.n.replyPlaceholderText || i18n("Type a reply…")
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                }
                CardButton {
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.8)
                    primary: true
                    enabled: replyField.text !== ""
                    iconName: "go-up-symbolic"
                    label: card.n.replySubmitButtonText || i18n("Send")
                    onClicked: card.sendReply()
                }
            }
        }
    }
}
