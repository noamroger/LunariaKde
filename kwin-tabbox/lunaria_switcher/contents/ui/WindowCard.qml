// One window of the switcher: its thumbnail, then its icon, title and a close
// button, as under the previews of the LunariaOS bar.
import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.kwin as KWin
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Item {
    id: card
    required property int index
    required property var model
    property int pad: 8
    property int captionHeight: 32
    property bool current: false
    property bool closeable: false
    property size screenSize
    signal activated()
    signal closed()

    // "Show desktop", and windows KWin has no picture of, have no size
    readonly property bool pictured: thumbnail.implicitWidth > 0 && thumbnail.implicitHeight > 0
    readonly property real shape: pictured ? thumbnail.implicitWidth / thumbnail.implicitHeight : 1.6

    Accessible.role: Accessible.ListItem
    Accessible.name: model.caption

    Rectangle {     // under the pointer
        anchors.fill: parent
        radius: Theme.radiusPopup - Theme.popupRim + 4
        color: Theme.glassText
        opacity: mouse.containsMouse && !card.current ? 0.07 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationHover } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.LeftButton) {
                card.activated();
            } else if (card.closeable) {
                card.closed();
            }
        }
    }

    Item {
        id: picture
        x: card.pad
        y: card.pad
        width: card.width - card.pad * 2
        height: card.height - card.pad * 2 - card.captionHeight

        Rectangle {
            anchors.fill: parent
            visible: !card.pictured
            radius: Theme.radiusItem
            color: Qt.rgba(1, 1, 1, 0.07)
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.min(Kirigami.Units.iconSizes.huge, parent.height * 0.6); height: width
                source: card.model.icon
            }
        }

        Item {
            id: fitted      // the exact place of the picture: narrow windows are centred
            anchors.centerIn: parent
            width: Math.min(picture.width, picture.height * card.shape)
            height: width / card.shape
            visible: card.pictured

            // Windows bring their own round corners, except when maximized.
            // Only those are drawn through a mask, which costs a little.
            readonly property bool square: thumbnail.implicitWidth >= card.screenSize.width - 1
            layer.enabled: square
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
            KWin.WindowThumbnail {
                id: thumbnail
                anchors.fill: parent
                wId: card.model.windowId
            }
        }
        Rectangle {
            id: mask
            anchors.fill: fitted
            radius: 8
            visible: false
            layer.enabled: fitted.square
            layer.smooth: true
        }
    }

    Item {
        id: caption
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: card.pad }
        anchors.bottomMargin: 0
        height: card.captionHeight + card.pad

        Kirigami.Icon {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.smallMedium; height: width
            source: card.model.icon
        }
        PlasmaComponents.Label {
            anchors {
                left: icon.right; leftMargin: Kirigami.Units.smallSpacing * 1.5
                right: close.visible ? close.left : parent.right
                verticalCenter: parent.verticalCenter
            }
            text: card.model.caption
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 1
            color: Theme.glassText
            opacity: card.current ? 1 : 0.8
            font.weight: Font.Medium
        }
        MouseArea {
            id: close
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.smallSpacing; height: width
            visible: card.closeable && (card.current || mouse.containsMouse || containsMouse)
            hoverEnabled: true
            onClicked: card.closed()
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Theme.glassText
                opacity: close.pressed ? 0.28 : close.containsMouse ? 0.18 : 0
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.small; height: width
                source: "window-close-symbolic"
                isMask: true
                color: Theme.glassText
            }
        }
    }
}
