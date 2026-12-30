// A phone connected with KDE Connect: battery, ring, files, clipboard.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ListRow {
    id: card
    required property var phone
    signal used()
    clickable: false
    icon: "smartphone-symbolic"
    title: phone.name
    detail: phone.charge < 0 ? i18n("Connected")
        : phone.charging ? i18n("Connected · %1%, charging", phone.charge) : i18n("Connected · %1%", phone.charge)
    IconButton {
        visible: card.phone.canSendClipboard
        icon: "edit-paste-symbolic"
        label: i18n("Send the clipboard")
        onClicked: card.phone.sendClipboard()
    }
    IconButton {
        visible: card.phone.canBrowse
        icon: "document-open-folder-symbolic"
        label: i18n("Browse the files")
        onClicked: { card.phone.browse(); card.used(); }
    }
    IconButton {
        visible: card.phone.canRing
        icon: "notifications-symbolic"
        label: i18n("Ring")
        onClicked: card.phone.ring()
    }
}
