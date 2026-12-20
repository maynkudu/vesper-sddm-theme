import QtQuick

AnimatedImage {
    readonly property bool ready: status === Image.Ready && frameCount > 1
    cache: false
    fillMode: Image.PreserveAspectCrop
    onStatusChanged: if (status === Image.Error)
        console.warn("Vesper: using the still wallpaper:", source)
}
