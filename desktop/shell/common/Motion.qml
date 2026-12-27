pragma Singleton
import QtQuick
import Quickshell

// The one motion rule: same curve and pace everywhere, slightly quicker going away.
Singleton {
    readonly property real speed: Math.max(0.2, Settings.speed)
    readonly property int enter: 420 / speed
    readonly property int leave: 280 / speed
    readonly property int quick: 180 / speed
    readonly property list<real> curve: [0.22, 1.12, 0.32, 1, 1, 1]
    readonly property list<real> plain: [0.2, 0.9, 0.2, 1, 1, 1]
}
