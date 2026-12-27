import QtQuick
import Quickshell
import Quickshell.Io
import "../common/Palette.js" as Palette
import qs.common

// Prepares what the lock and the login screen show: the wallpaper, its colours and the GitHub activity
// of the account the "gh" tool is signed in with. Without "gh" that card is left out.
Scope {
    id: root
    property string git: ""
    readonly property string look: Theme.colours.length && Settings.wallpaper ? Palette.look(Theme.colours, Theme.dark) + (git ? `\ngit="${git}"` : "") : ""
    readonly property string job: Settings.wallpaper + look
    onJobChanged: if (look) soon.restart()
    Timer { id: soon; interval: 700; onTriggered: { if (making.running) return restart(); making.command = [Quickshell.shellDir + "/../scripts/look.sh", Settings.dir, Settings.wallpaper, root.look]; making.running = true } }
    Process { id: making }

    Timer { interval: root.git ? 1800000 : 120000; running: true; repeat: true; onTriggered: ask.running = true }
    Process {
        id: ask
        running: true
        command: ["gh", "api", "graphql", "-f", "query=query{viewer{login contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{contributionCount}}}}}}"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const me = JSON.parse(text).data.viewer, year = me.contributionsCollection.contributionCalendar
                    const weeks = year.weeks.slice(-24).map(w => w.contributionDays.map(d => d.contributionCount)), peak = Math.max(4, ...weeks.map(w => Math.max(...w)))
                    root.git = me.login + "|" + year.totalContributions + "|" + weeks.map(w => w.map(n => n ? Math.max(1, Math.round(9 * Math.sqrt(n / peak))) : 0).join("")).join(",")
                } catch (e) { }
            }
        }
    }
}
