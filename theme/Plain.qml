import QtQuick

Rectangle {
    id: field
    property int count
    property real now
    signal submit
    width: 420
    height: 82
    radius: 41
    color: "#" + theme.surfaceContainerHighest
    Glyph {
        x: 24
        anchors.verticalCenter: parent.verticalCenter
        kind: "lock"
        open: win.busy
        ink: "#" + theme.value("onSurface", "f8e0e1")
        hole: field.color
    }
    Text {
        anchors.centerIn: parent
        text: field.count ? "•".repeat(Math.min(16, field.count)) : "Password"
        color: "#" + theme.value("onSurface", "f8e0e1")
        font.pixelSize: 22
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 62
        height: 62
        radius: 31
        color: "#" + theme.primary
        Text {
            anchors.centerIn: parent
            text: "→"
            font.pixelSize: 30
            color: "#" + theme.value("onPrimary", "603339")
        }
        TapHandler {
            onTapped: field.submit()
        }
    }
}
