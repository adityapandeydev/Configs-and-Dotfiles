import QtQuick
import Quickshell.Io
import qs.common
import qs.widgets

// Contributions of the account the "gh" tool is signed in with.
Card {
    id: root
    width: 416; height: 172
    property var account: null
    readonly property var weeks: account ? account.contributionsCollection.contributionCalendar.weeks.slice(-27) : []
    readonly property int peak: Math.max(4, ...weeks.map(w => Math.max(...w.contributionDays.map(d => d.contributionCount))))
    Timer { interval: 1800000; running: true; repeat: true; onTriggered: ask.running = true }
    Process {
        id: ask
        running: true
        command: ["gh", "api", "graphql", "-f", "query=query{viewer{login contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{contributionCount}}}}}}"]
        stdout: StdioCollector { onStreamFinished: { try { root.account = JSON.parse(text).data.viewer } catch (e) { } } }
    }
    Label { x: 20; y: 14; text: root.account?.login ?? "GitHub"; font.pixelSize: 14; font.weight: Font.Black }
    Label { anchors { right: parent.right; rightMargin: 20 } y: 15; font.pixelSize: 13; font.weight: Font.Bold; color: Theme.accent; text: root.account ? root.account.contributionsCollection.contributionCalendar.totalContributions + " this year" : "Not reachable" }
    Row {
        x: 20; y: 46; spacing: 3
        Repeater {
            model: root.weeks
            Column {
                required property var modelData
                spacing: 3
                Repeater {
                    model: parent.modelData.contributionDays
                    Rectangle { required property var modelData; readonly property int n: modelData.contributionCount; width: 11; height: 11; radius: 3; color: n ? Qt.alpha(Theme.accent, 0.3 + 0.7 * Math.min(1, Math.sqrt(n / root.peak))) : Theme.raised }
                }
            }
        }
    }
}
