import QtQuick

// An icon on a circle that morphs and takes the accent colour when active.
Item {
    id: chip
    property string kind
    property bool active
    property color accent: "#" + theme.primary
    property color accentInk: "#" + theme.value("onPrimary", "603339")
    property color base: "#" + theme.surfaceContainerHighest
    property color ink: "#" + theme.value("onSurface", "f8e0e1")
    property alias glyph: icon
    property real amount: active ? 1 : 0
    property color fill: active ? accent : Qt.tint(base, Qt.alpha(accent, 0.2))
    implicitWidth: 44
    implicitHeight: 44
    Behavior on amount {
        NumberAnimation {
            duration: win.ms(380)
            easing.type: Easing.OutBack
        }
    }
    Behavior on fill {
        ColorAnimation {
            duration: win.ms(160)
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: chip.fill
        visible: blob.status !== Loader.Ready
    }
    Loader {
        id: blob
        anchors.fill: parent
        active: GraphicsInfo.api !== GraphicsInfo.Unknown && GraphicsInfo.api !== GraphicsInfo.Software && !win.reduced
        source: "Blob.qml"
        onLoaded: {
            item.kind = chip.kind;
            item.implicitSize = chip.implicitWidth;
            item.color = Qt.binding(() => chip.fill);
            item.amount = Qt.binding(() => chip.amount);
        }
    }
    Glyph {
        id: icon
        anchors.centerIn: parent
        width: chip.width * 0.64
        height: width
        kind: chip.kind
        active: chip.active
        ink: chip.active ? chip.accentInk : chip.ink
        hole: chip.fill
    }
}
