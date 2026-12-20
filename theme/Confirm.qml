import QtQuick
import QtQuick.Templates as T

// Asks before restarting or powering off. Cancel has focus first.
FocusScope {
    id: ask
    property string action: ""
    property bool shown: false
    signal accepted(string action)
    signal closed
    function open(name: string) {
        action = name;
        shown = true;
        cancel.forceActiveFocus();
        chip.glyph.play();
    }
    function close() {
        shown = false;
        closed();
    }
    property real reveal: shown ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.ms(ask.shown ? 420 : 160)
            easing.type: ask.shown ? Easing.OutQuart : Easing.InCubic
        }
    }
    visible: reveal > 0
    enabled: shown
    Keys.onEscapePressed: close()
    Rectangle {
        anchors.fill: parent
        color: "#" + theme.background
        opacity: 0.72 * ask.reveal
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: ask.close()
        }
    }
    component Choice: T.AbstractButton {
        id: choice
        property bool strong: false
        hoverEnabled: true
        implicitWidth: 196
        implicitHeight: 64
        scale: down ? 0.95 : 1
        Behavior on scale {
            NumberAnimation {
                duration: win.ms(120)
            }
        }
        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        background: Rectangle {
            // Corners tighten on hover, as in Material's expressive buttons.
            radius: choice.hovered ? 20 : 32
            color: choice.strong ? "#" + theme.primary : Qt.tint("#" + theme.surfaceContainerHighest, Qt.alpha("#" + theme.primary, choice.hovered ? 0.3 : 0.16))
            Behavior on radius {
                NumberAnimation {
                    duration: win.ms(220)
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: win.ms(140)
                }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -5
                radius: parent.radius + 5
                color: "transparent"
                border.width: 3
                border.color: "#" + theme.primary
                visible: choice.visualFocus
            }
        }
        contentItem: Text {
            text: choice.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: "Space Grotesk"
            font.pixelSize: 21
            font.weight: 600
            color: choice.strong ? "#" + theme.value("onPrimary", "603339") : "#" + theme.value("onSurface", "f8e0e1")
        }
    }
    Rectangle {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 40 * (1 - ask.reveal)
        width: 476
        height: 336
        radius: 48
        color: "#" + theme.surfaceContainerHighest
        opacity: ask.reveal
        scale: 0.92 + 0.08 * ask.reveal
        MouseArea {
            anchors.fill: parent
        }
        Chip {
            id: chip
            implicitWidth: 104
            implicitHeight: 104
            y: 36
            anchors.horizontalCenter: parent.horizontalCenter
            kind: ask.action === "Restart" ? "restart" : "power"
            active: ask.shown
        }
        Text {
            y: 168
            anchors.horizontalCenter: parent.horizontalCenter
            text: ask.action === "Restart" ? "Restart this computer?" : "Power off this computer?"
            font.family: "Space Grotesk"
            font.pixelSize: 28
            font.weight: 600
            color: "#" + theme.value("onSurface", "f8e0e1")
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 236
            spacing: 16
            Choice {
                id: cancel
                focus: true
                text: "Cancel"
                KeyNavigation.tab: confirm
                KeyNavigation.backtab: confirm
                KeyNavigation.right: confirm
                onClicked: ask.close()
            }
            Choice {
                id: confirm
                strong: true
                text: ask.action
                KeyNavigation.tab: cancel
                KeyNavigation.backtab: cancel
                KeyNavigation.left: cancel
                onClicked: {
                    const name = ask.action;
                    ask.close();
                    ask.accepted(name);
                }
            }
        }
    }
}
