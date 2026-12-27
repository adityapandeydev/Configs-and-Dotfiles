pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

// System numbers. Measured only while something shows them.
Singleton {
    id: root
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real temp: 0
    property real down: 0
    property real up: 0
    property real uptime: 0
    property var last: null
    property int watchers: 0         // desktop widgets that need the numbers

    function rate(n) { return n >= 1e6 ? (n / 1e6).toFixed(1) + " MB/s" : Math.round(n / 1e3) + " KB/s" }
    function since(s) { const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60); return (d ? d + " d " : "") + (h ? h + " h " : "") + (d ? "" : m + " min") }

    Process {
        running: Ui.open === "system" || root.watchers > 0
        onRunningChanged: if (!running) root.last = null
        command: ["bash", "-c", `
            for h in /sys/class/hwmon/hwmon*; do case "$(<"$h/name")" in coretemp|k10temp|zenpower) T=$h/temp1_input; break;; esac; done
            while :; do
                read -r _ a b c d e f g h _ < /proc/stat
                M=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print t, a}' /proc/meminfo)
                I=$(ip route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
                N=$(awk -v i="$I:" '{sub(/^ +/,"")} index($0,i)==1 {sub(/^[^:]*:/,""); print $1, $9}' /proc/net/dev)
                D=$(df -P / | awk 'NR==2{print $3, $3+$4}')
                read -r U _ < /proc/uptime
                echo "$((a+b+c+f+g+h)) $((a+b+c+d+e+f+g+h)) $M $D $(cat "$T" 2>/dev/null || echo 0) $U \${N:-0 0}"
                if [ -z "$S" ]; then S=1; sleep 0.4; else sleep 2; fi
            done`]
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(" ").map(Number), t = Date.now(), p = root.last
                root.ram = 1 - v[3] / v[2]; root.disk = v[4] / v[5]; root.temp = v[6] / 1000; root.uptime = v[7]
                if (p) {
                    if (v[1] > p.v[1]) root.cpu = (v[0] - p.v[0]) / (v[1] - p.v[1])
                    const s = (t - p.t) / 1000
                    root.down = Math.max(0, (v[8] - p.v[8]) / s); root.up = Math.max(0, (v[9] - p.v[9]) / s)
                }
                root.last = { v: v, t: t }
            }
        }
    }
}
