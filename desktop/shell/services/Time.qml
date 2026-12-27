pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property date now: clock.date
    readonly property string text: Qt.formatDateTime(clock.date, "HH:mm")
    SystemClock { id: clock; precision: SystemClock.Minutes }
}
