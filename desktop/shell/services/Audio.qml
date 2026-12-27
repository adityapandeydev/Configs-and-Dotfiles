pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real mic: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    function setVolume(v) { if (sink?.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1, v)) } }
    function setMic(v) { if (source?.audio) { source.audio.muted = false; source.audio.volume = Math.max(0, Math.min(1, v)) } }
    // Same limits as the volume keys.
    function nudge(d) { if (sink?.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1.5, volume + d)) } }
    function nudgeMic(d) { if (source?.audio) { source.audio.muted = false; source.audio.volume = Math.max(0, Math.min(1, mic + d)) } }
    function toggleMic() { if (source?.audio) source.audio.muted = !source.audio.muted }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted }
}
