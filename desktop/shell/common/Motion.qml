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
    // The spring from the mockup (stiffness 200, damping 25). Slower start, so the travel is easy to see.
    readonly property int springTime: 560 / speed
    readonly property list<real> spring: [0.04762, 0, 0.09524, 0.1817, 0.1429, 0.3315, 0.1905, 0.4812, 0.2381, 0.6156, 0.2857, 0.7107, 0.3333, 0.8058, 0.381, 0.8666, 0.4286, 0.9068, 0.4762, 0.9469, 0.5238, 0.9673, 0.5714, 0.9799, 0.619, 0.9925, 0.6667, 0.9973, 0.7143, 0.9999, 0.7619, 1.002, 0.8095, 1.003, 0.8571, 1.003, 0.9048, 1.003, 0.9524, 1, 1, 1]
    readonly property list<real> plain: [0.2, 0.9, 0.2, 1, 1, 1]
}
