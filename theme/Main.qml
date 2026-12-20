import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.VirtualKeyboard
import QtCore

Rectangle {
    id: win
    readonly property bool synced: config.boolValue("Sync")
    width: 1920
    height: 1080
    readonly property string base: "file:///var/lib/vesper/"
    Settings {
        id: theme
        location: win.synced ? win.base + "palette.ini" : Qt.resolvedUrl("defaults.ini")
        property string primary: "f6b6bc"
        property string surfaceContainerHighest: "302224"
        property string background: "130c0d"
    }
    // The exporter writes live.ini only while a matching live.mp4 is in place.
    Settings {
        id: exported
        location: win.synced ? win.base + "live.ini" : Qt.resolvedUrl("defaults.ini")
        property bool live: false
    }
    function local(path: string): string {
        return path ? Qt.resolvedUrl(path.split("/").map(encodeURIComponent).join("/")).toString() : "";
    }
    readonly property string background: local(config.stringValue("Background"))
    readonly property bool isVideo: /\.(mp4|m4v|mov|mkv|webm|avi)$/i.test(background)
    readonly property bool isAnimated: /\.(gif|webp)$/i.test(background)
    readonly property string still: synced ? base + "wall.png" : local(config.stringValue("Fallback")) || (!isVideo && background) || "dusk.png"
    readonly property string motion: synced ? (exported.live ? base + "live.mp4" : "") : isVideo || isAnimated ? background : ""
    // Software rendering and reduced motion keep the still wallpaper.
    readonly property bool playable: motion !== "" && !reduced && config.stringValue("Live") !== "false" && GraphicsInfo.api !== GraphicsInfo.Unknown && GraphicsInfo.api !== GraphicsInfo.Software
    color: "#" + theme.background
    property bool reduced: config.boolValue("ReducedMotion")
    property real t: reduced ? 2 : elapsed
    property real liveTime: 0
    FrameAnimation {
        running: win.opened && pulse.running
        onTriggered: win.liveTime += frameTime
    }
    Timer {
        id: pulse
        interval: 1200
    }
    property real elapsed: 0
    NumberAnimation on elapsed {
        from: 0
        to: 1.6
        duration: 1600
    }
    property bool opened: false
    property real progress: opened ? 1 : 0
    Behavior on progress {
        enabled: !reduced
        NumberAnimation {
            duration: 850
            easing.type: Easing.OutQuart
        }
    }
    function ease(x: real): real {
        return x < 0 ? 0 : x > 1 ? 1 : 1 - Math.pow(1 - x, 4);
    }
    property real p: progress
    property bool busy: false
    property bool error: false
    function submit() {
        if (!account.editText.trim()) {
            account.forceActiveFocus();
            return;
        }
        if (busy || !password.length || session.currentIndex < 0)
            return;
        busy = true;
        sddm.login(account.editText.trim(), password.text, session.currentIndex);
        password.clear();
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            win.busy = false;
            win.error = true;
            password.forceActiveFocus();
        }
    }
    Component.onCompleted: password.forceActiveFocus()
    property date today: new Date()
    property string time: Qt.formatTime(today, "hh:mm ap").split(" ")[0]
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: win.today = new Date()
    }
    Item {
        id: stage
        anchors.fill: parent
        focus: true
        TextInput {
            id: password
            width: 1
            height: 1
            opacity: 0
            focus: true
            echoMode: TextInput.Password
            readOnly: win.busy
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            onTextChanged: {
                pulse.restart();
                if (length) {
                    win.opened = true;
                    win.error = false;
                }
            }
            onAccepted: {
                if (!win.opened)
                    win.opened = true;
                else
                    win.submit();
            }
            Keys.onEscapePressed: {
                clear();
                panel.requested = false;
                win.opened = false;
                win.error = false;
                Qt.inputMethod.hide();
            }
        }
        TapHandler {
            onTapped: {
                win.opened = true;
                password.forceActiveFocus();
            }
        }
        Item {
            width: 1920
            height: 1080
            scale: Math.min(stage.width / 1920, stage.height / 1080)
            anchors.centerIn: parent
            clip: true
            Image {
                id: wall
                anchors.fill: parent
                source: win.still
                onStatusChanged: if (status === Image.Error && !source.toString().endsWith("dusk.png"))
                    source = "dusk.png"
                sourceSize.width: 2048
                fillMode: Image.PreserveAspectCrop
                scale: 1 + 0.045 * p + 0.06 * (1 - ease(t / 1.6))
            }
            // Sits over the still and appears once it has a frame to show.
            Loader {
                id: live
                readonly property bool ready: status === Loader.Ready && item.ready
                anchors.fill: parent
                scale: wall.scale
                active: win.playable
                source: win.isAnimated && !win.synced ? "Gif.qml" : "Video.qml"
                onLoaded: item.source = win.motion
                opacity: ready ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 600
                    }
                }
            }
            Image {
                anchors.fill: parent
                visible: live.opacity < 1
                source: wall.source
                sourceSize.width: 70
                smooth: true
                scale: wall.scale
                opacity: p
            }
            // The still above blurs by upscaling. Moving frames shimmer that way, so blur them properly.
            MultiEffect {
                anchors.fill: parent
                visible: live.ready && p > 0
                source: live.ready ? live : null
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: 64
                scale: wall.scale
                opacity: p * live.opacity
            }
            Rectangle {
                anchors.fill: parent
                color: "#180f12"
                opacity: 0.12 + 0.4 * p
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: "#671e1114"
                    }
                    GradientStop {
                        position: 0.58
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: "#9b160e11"
                    }
                }
            }
            Item {
                visible: !panel.visible
                x: 960
                y: 350 - 202 * p
                scale: 1 - 0.65 * p
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -194
                    text: Qt.formatDate(win.today, "dddd, d MMMM")
                    font.family: "Space Grotesk"
                    font.pixelSize: 34
                    font.weight: 550
                    color: "#fff3e8"
                    opacity: ease(t / 0.65)
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -158
                    spacing: -9
                    Repeater {
                        model: win.time.length
                        Item {
                            required property int index
                            width: digit.implicitWidth
                            height: 310
                            clip: true
                            Text {
                                id: digit
                                text: win.time[index]
                                font.family: "Space Grotesk"
                                font.weight: 700
                                font.pixelSize: 310
                                color: text === ":" ? ("#" + theme.primary) : "#fff4e9"
                                y: (parent.height - height) / 2 + 298 * (1 - ease((t - index * 0.065) / 0.85))
                            }
                        }
                    }
                }
            }
            Column {
                y: (panel.visible ? 210 : 356) + 65 * (1 - p)
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 22
                opacity: p
                Item {
                    width: 140
                    height: 140
                    anchors.horizontalCenter: parent.horizontalCenter
                    Text {
                        anchors.centerIn: parent
                        text: account.editText.charAt(0).toUpperCase() || "?"
                        font.family: "Space Grotesk"
                        font.pixelSize: 68
                        color: "white"
                        visible: !avatar.visible
                    }
                    Canvas {
                        id: avatar
                        property bool ready: false
                        anchors.fill: parent
                        property string face: win.base + "avatar.png"
                        visible: ready && account.editText === theme.value("avatarUser", "")
                        Component.onCompleted: if (win.synced && theme.value("avatarUser", ""))
                            loadImage(face)
                        onImageLoaded: {
                            ready = isImageLoaded(face);
                            requestPaint();
                        }
                        onPaint: {
                            if (!isImageLoaded(face))
                                return;
                            const ctx = getContext("2d");
                            ctx.beginPath();
                            ctx.arc(70, 70, 70, 0, Math.PI * 2);
                            ctx.clip();
                            ctx.drawImage(face, 0, 0, 140, 140);
                        }
                    }
                }
                ComboBox {
                    id: account
                    anchors.horizontalCenter: parent.horizontalCenter
                    model: userModel
                    textRole: "name"
                    editable: true
                    currentIndex: Math.max(0, userModel.lastIndex)
                    width: 340
                    height: 60
                    enabled: win.opened && !win.busy
                    background: Rectangle {
                        radius: 30
                        color: account.activeFocus ? "#88221c26" : "transparent"
                    }
                    contentItem: TextField {
                        text: account.editText
                        placeholderText: "Username"
                        horizontalAlignment: Text.AlignHCenter
                        font.family: "Space Grotesk"
                        font.pixelSize: 36
                        color: "#fff4ed"
                        background: null
                        onAccepted: password.forceActiveFocus()
                    }
                    onEditTextChanged: password.clear()
                    onActivated: password.forceActiveFocus()
                }
                Loader {
                    source: GraphicsInfo.api === GraphicsInfo.Software || win.reduced ? "Plain.qml" : "MaskRow.qml"
                    onStatusChanged: if (status === Loader.Error && !source.toString().endsWith("Plain.qml"))
                        source = "Plain.qml"
                    onLoaded: {
                        item.submit.connect(win.submit);
                        item.count = Qt.binding(() => password.length);
                        item.now = Qt.binding(() => win.liveTime);
                    }
                    TapHandler {
                        onTapped: password.forceActiveFocus()
                    }

                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: win.busy ? "Signing in…" : "Incorrect password. Try again."
                    opacity: win.busy || win.error ? 1 : 0
                    color: "#ffd9dc"
                    font.family: "Space Grotesk"
                    font.pixelSize: 23
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 965
                spacing: 14
                opacity: (1 - p) * ease((t - .45) / .65)
                Text {
                    text: "\ue897"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 28
                    color: ("#" + theme.primary)
                }
                Text {
                    text: "Type to sign in"
                    font.family: "Space Grotesk"
                    font.pixelSize: 24
                    color: "#fff4e9"
                }
            }
        }
    }

    Row {
        visible: win.opened
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 30
        spacing: 12
        ComboBox {
            id: session
            model: sessionModel
            textRole: "name"
            currentIndex: Math.max(0, sessionModel.lastIndex)
            width: 250
            height: 44
            onActivated: password.forceActiveFocus()
            background: Rectangle {
                radius: 22
                color: ("#" + theme.surfaceContainerHighest)
            }
            contentItem: Text {
                text: session.displayText
                color: "white"
                verticalAlignment: Text.AlignVCenter
            }
        }
        ActionButton {
            label: "Keyboard"
            onClicked: {
                password.forceActiveFocus();
                panel.requested = !panel.requested;
                if (panel.requested)
                    Qt.inputMethod.show();
                else
                    Qt.inputMethod.hide();
            }
        }
    }
    Row {
        visible: win.opened
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 30
        spacing: 12
        ActionButton {
            label: "Restart"
            visible: sddm.canReboot
            onClicked: confirm.action = "Restart"
        }
        ActionButton {
            label: "Power off"
            visible: sddm.canPowerOff
            onClicked: confirm.action = "Power off"
        }
    }
    component ActionButton: Button {
        required property string label
        horizontalPadding: 20
        implicitHeight: 44
        background: Rectangle {
            radius: 22
            color: parent.hovered || parent.visualFocus ? ("#" + theme.value("onPrimary", "603339")) : ("#" + theme.surfaceContainerHighest)
        }
        contentItem: Text {
            text: parent.label
            font.family: "Space Grotesk"
            font.pixelSize: 18
            color: "white"
            verticalAlignment: Text.AlignVCenter
        }
    }
    Dialog {
        id: confirm
        anchors.centerIn: parent
        modal: true
        property string action: ""
        title: action + "?"
        onActionChanged: if (action)
            open()
        standardButtons: Dialog.Yes | Dialog.Cancel
        onAccepted: if (action === "Restart")
            sddm.reboot()
        else
            sddm.powerOff()
        onClosed: {
            action = "";
            password.forceActiveFocus();
        }
    }
    InputPanel {
        id: panel
        property bool requested: false
        visible: requested && active && win.opened
        width: Math.min(parent.width, 950)
        anchors.horizontalCenter: parent.horizontalCenter
        y: active ? parent.height - height : parent.height
    }
}
