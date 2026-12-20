import QtQuick
import M3Shapes

Rectangle {
    id: field
    property int count
    property real now
    property bool reduced
    signal submit
    property real start: -10
    property var shapes: [MaterialShape.Sunny, MaterialShape.Diamond, MaterialShape.Fan, MaterialShape.Ghostish, MaterialShape.SoftBurst, MaterialShape.Arch, MaterialShape.Cookie4Sided, MaterialShape.Triangle, MaterialShape.Gem, MaterialShape.ClamShell]
    property real expansion: reduced ? Number(count > 0) : count ? curve((now - start) / .36) : 1 - curve((now - start) / .32)
    function curve(x: real): real {
        return 1 - Math.pow(1 - Math.max(0, Math.min(1, x)), 3);
    }
    property bool filled: count > 0
    onFilledChanged: start = now
    width: 330 + 160 * expansion
    height: 82
    radius: 41
    color: ("#ed" + theme.surfaceContainerHighest)
    Glyph {
        id: lock
        x: 24
        anchors.verticalCenter: parent.verticalCenter
        kind: "lock"
        open: win.busy
        ink: "#" + theme.value("onSurface", "f8e0e1")
        hole: field.color
    }
    onCountChanged: lock.play()
    Text {
        anchors.centerIn: parent
        text: "Password"
        font.family: "Space Grotesk"
        font.pixelSize: 23
        color: ("#" + theme.value("onSurface", "f8e0e1"))
        opacity: 1 - field.expansion
    }
    Item {
        x: 64
        width: parent.width - 148
        height: parent.height
        clip: true
        Row {
            x: Math.min((parent.width - width) / 2, parent.width - width)
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 32
                Item {
                    id: slot
                    required property int index
                    property bool active: index < Math.min(field.count, 32)
                    property real stamp: -10
                    onActiveChanged: stamp = field.now
                    property real age: field.now - stamp
                    property real reveal: field.reduced ? Number(active) : active ? field.curve(age / .17) : 1 - field.curve(age / .16)
                    property real settle: field.reduced || !active ? 1 : field.curve((age - .35) / .30)
                    width: reveal * (34 - 11 * settle)
                    height: 36
                    MaterialShape {
                        anchors.centerIn: parent
                        implicitSize: 30
                        fromShape: field.shapes[slot.index % field.shapes.length]
                        toShape: MaterialShape.Circle
                        morphProgress: slot.settle
                        opacity: slot.reveal
                        scale: slot.reveal * (1 - slot.settle / 3)
                        color: Qt.tint(("#" + theme.value("onSurface", "f8e0e1")), Qt.alpha("#" + theme.primary, 1 - slot.settle))
                    }
                }
            }
        }
    }
    MaterialShape {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 62
        rotation: 90
        fromShape: MaterialShape.Circle
        toShape: MaterialShape.Arrow
        morphProgress: field.expansion
        scale: win.busy ? 0 : 1 - .31 * field.expansion
        Behavior on scale {
            enabled: win.busy
            NumberAnimation {
                duration: win.ms(180)
            }
        }
        color: ("#" + theme.primary)
        TapHandler {
            onTapped: if (field.count)
                field.submit()
        }
    }
    Text {
        x: parent.width - 57
        anchors.verticalCenter: parent.verticalCenter
        text: "\ue5c8"
        font.family: "Material Symbols Rounded"
        font.pixelSize: 32
        color: ("#" + theme.value("onPrimary", "603339"))
        opacity: 1 - field.expansion
    }
    // Replaces the arrow while SDDM checks the password.
    MaterialShape {
        anchors.right: parent.right
        anchors.rightMargin: 17
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 48
        shape: MaterialShape.Cookie9Sided
        color: "#" + theme.primary
        scale: win.busy ? 1 : 0
        visible: scale > 0
        Behavior on scale {
            NumberAnimation {
                duration: win.ms(260)
                easing.type: Easing.OutBack
            }
        }
        RotationAnimation on rotation {
            running: win.busy
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 1800
        }
    }
}
