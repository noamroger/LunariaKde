// Gives the timer its words: TimerStore is a singleton, out of reach of the
// translations, so each widget that shows it holds one of these. "%1" and "%2"
// stay in the texts: TimerStore fills them in.
import QtQml

QtObject {
    Component.onCompleted: TimerStore.words = {
        title: i18n("Time's up"),
        ended: i18n("Your %1 timer has ended.", "%1"),
        endedAt: i18n("Your %1 timer ended at %2.", "%1", "%2")
    }
}
