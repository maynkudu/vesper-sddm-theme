import QtQuick
import QtMultimedia

// Loaded only when a video is configured, so QtMultimedia stays optional.
Item {
    id: clip
    property alias source: player.source
    property bool shown: false
    readonly property bool ready: shown && player.error === MediaPlayer.NoError
    // No AudioOutput: playback is always silent.
    MediaPlayer {
        id: player
        videoOutput: output
        loops: MediaPlayer.Infinite
        onSourceChanged: if (source.toString())
            play()
        onErrorOccurred: (error, message) => console.warn("Vesper: using the still wallpaper:", message)
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
    Connections {
        target: output.videoSink
        enabled: !clip.shown
        function onVideoFrameChanged() {
            clip.shown = true;
        }
    }
}
