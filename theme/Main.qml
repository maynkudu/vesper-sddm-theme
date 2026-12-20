import QtQuick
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
    function ms(duration: int): int {
        return reduced ? 0 : duration;
    }
    // Controls follow the same 1920 × 1080 scale as the clock.
    readonly property real unit: Math.min(width / 1920, height / 1080)
    // Size of the fields, buttons and dialogs relative to the clock and avatar.
    readonly property real controlScale: 0.8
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
        if (!account.text.trim()) {
            account.forceActiveFocus();
            return;
        }
        if (busy || !password.length || sessions.currentIndex < 0)
            return;
        busy = true;
        sddm.login(account.text.trim(), password.text, sessions.currentIndex);
        password.clear();
    }
    property real nudge: 0
    SequentialAnimation {
        id: shake
        loops: 1
        NumberAnimation {
            target: win
            property: "nudge"
            to: -18
            duration: 60
        }
        NumberAnimation {
            target: win
            property: "nudge"
            to: 0
            duration: 520
            easing.type: Easing.OutElastic
            easing.amplitude: 1.6
            easing.period: 0.28
        }
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            win.busy = false;
            win.error = true;
            if (!win.reduced)
                shake.restart();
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
                id: form
                z: 1
                y: (panel.visible ? 210 : 356) + 65 * (1 - p)
                scale: win.controlScale
                transformOrigin: Item.Top
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 22
                opacity: p
                // The avatar keeps its full size while the other controls shrink.
                Item {
                    width: 140 / win.controlScale
                    height: width
                    anchors.horizontalCenter: parent.horizontalCenter
                    Item {
                        width: 140
                        height: 140
                        anchors.centerIn: parent
                        scale: 1 / win.controlScale
                        Text {
                            anchors.centerIn: parent
                            text: account.text.charAt(0).toUpperCase() || "?"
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
                            visible: ready && account.text === theme.value("avatarUser", "")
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
                }
                Item {
                    width: 420
                    height: 60
                    z: 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    enabled: win.opened && !win.busy
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: parent.height
                        radius: 30
                        color: "#" + theme.surfaceContainerHighest
                        opacity: account.activeFocus || people.shown ? 0.9 : over.hovered ? 0.5 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: win.ms(160)
                            }
                        }
                    }
                    HoverHandler {
                        id: over
                    }
                    TextInput {
                        id: account
                        anchors.fill: parent
                        anchors.leftMargin: 60
                        anchors.rightMargin: 60
                        text: people.currentName
                        Accessible.name: "Username"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        activeFocusOnTab: true
                        selectByMouse: true
                        clip: true
                        font.family: "Space Grotesk"
                        font.pixelSize: 36
                        color: "#fff4ed"
                        selectionColor: "#" + theme.primary
                        selectedTextColor: "#" + theme.value("onPrimary", "603339")
                        onTextChanged: password.clear()
                        onAccepted: password.forceActiveFocus()
                        Keys.onDownPressed: people.open()
                        Keys.onEscapePressed: password.forceActiveFocus()
                        Text {
                            anchors.centerIn: parent
                            visible: !account.text
                            text: "Username"
                            font: account.font
                            color: account.color
                            opacity: 0.7
                        }
                    }
                    Item {
                        visible: userModel.count > 1
                        width: 56
                        height: 60
                        anchors.right: parent.right
                        Accessible.name: "Choose account"
                        Accessible.role: Accessible.Button
                        Glyph {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            kind: "chevron"
                            open: people.shown
                            ink: "#fff4ed"
                        }
                        TapHandler {
                            gesturePolicy: TapHandler.ReleaseWithinBounds
                            onTapped: people.shown ? people.close() : people.open()
                        }
                    }
                    Sheet {
                        id: people
                        y: 68
                        width: parent.width
                        upward: false
                        model: userModel
                        currentIndex: Math.max(0, userModel.lastIndex)
                        onPicked: account.text = currentName
                        onClosed: password.forceActiveFocus()
                    }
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
                    anchors.horizontalCenterOffset: win.nudge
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
                Glyph {
                    id: hint
                    kind: "lock"
                    ink: "#" + theme.primary
                    hole: "#" + theme.background
                    Timer {
                        interval: 6000
                        running: !win.opened && !win.reduced
                        repeat: true
                        onTriggered: hint.play()
                    }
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

    Item {
        id: chrome
        width: win.width / scale
        height: win.height / scale
        scale: win.unit * win.controlScale
        transformOrigin: Item.TopLeft
        visible: win.p > 0
        enabled: win.opened && !win.busy
        MouseArea {
            anchors.fill: parent
            enabled: sessions.shown
            onClicked: sessions.close()
        }
        // The two groups rise from the bottom edge as the form opens.
        Row {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 36
            anchors.bottomMargin: 36 - 110 * (1 - win.p)
            spacing: 14
            Pill {
                kind: "session"
                text: sessions.currentName || "Session"
                Accessible.name: "Desktop session, " + text
                pinned: true
                chevron: true
                chevronOpen: sessions.shown
                onClicked: sessions.shown ? sessions.close() : sessions.open()
            }
            Pill {
                kind: "keyboard"
                text: "Keyboard"
                checked: panel.requested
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
        Sheet {
            id: sessions
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 36
            anchors.bottomMargin: 110
            model: sessionModel
            currentIndex: Math.max(0, sessionModel.lastIndex)
            onClosed: password.forceActiveFocus()
        }
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 36
            anchors.bottomMargin: 36 - 110 * (1 - win.p)
            spacing: 14
            Pill {
                kind: "restart"
                text: "Restart"
                visible: sddm.canReboot
                onClicked: confirm.open("Restart")
            }
            Pill {
                kind: "power"
                text: "Power off"
                visible: sddm.canPowerOff
                accent: "#" + theme.value("error", "ffb4ab")
                accentInk: "#" + theme.background
                onClicked: confirm.open("Power off")
            }
        }
        Confirm {
            id: confirm
            anchors.fill: parent
            onAccepted: action => action === "Restart" ? sddm.reboot() : sddm.powerOff()
            onClosed: password.forceActiveFocus()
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
