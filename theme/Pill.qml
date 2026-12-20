import QtQuick
import QtQuick.Templates as T

// Button that shows its icon, then opens to show its label on hover, focus or while held open.
T.AbstractButton {
    id: pill
    property string kind
    property bool pinned: false
    property bool chevron: false
    property bool chevronOpen: false
    property color accent: "#" + theme.primary
    property color accentInk: "#" + theme.value("onPrimary", "603339")
    readonly property bool lit: hovered || visualFocus || checked
    property real spread: lit || pinned ? 1 : 0
    Accessible.name: text
    hoverEnabled: true
    focusPolicy: Qt.TabFocus
    implicitHeight: 60
    implicitWidth: 60 + spread * (label.implicitWidth + 26 + (chevron ? 30 : 0))
    scale: down ? 0.95 : 1
    Behavior on spread {
        NumberAnimation {
            duration: win.ms(pill.lit ? 340 : 220)
            easing.type: Easing.OutQuart
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: win.ms(120)
            easing.type: Easing.OutCubic
        }
    }
    background: Rectangle {
        radius: height / 2
        color: Qt.alpha("#" + theme.surfaceContainerHighest, 0.94)
        // Keyboard focus indicator.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -5
            radius: height / 2
            color: "transparent"
            border.width: 3
            border.color: pill.accent
            visible: pill.visualFocus
        }
    }
    contentItem: Item {
        clip: true
        Chip {
            x: 8
            y: 8
            kind: pill.kind
            active: pill.lit
            accent: pill.accent
            accentInk: pill.accentInk
        }
        Text {
            id: label
            x: 64 - 10 * (1 - pill.spread)
            anchors.verticalCenter: parent.verticalCenter
            text: pill.text
            textFormat: Text.PlainText
            font.family: "Space Grotesk"
            font.pixelSize: 21
            font.weight: 550
            color: "#" + theme.value("onSurface", "f8e0e1")
            opacity: pill.spread
        }
        Glyph {
            visible: pill.chevron
            width: 20
            height: 20
            x: 64 + label.implicitWidth + 10
            anchors.verticalCenter: parent.verticalCenter
            kind: "chevron"
            open: pill.chevronOpen
            ink: label.color
        }
    }
}
