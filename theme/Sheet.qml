import QtQuick

// List that opens from its trigger. Used for sessions and accounts.
FocusScope {
    id: sheet
    property var model
    property int currentIndex: 0
    property int cursor: 0
    property bool shown: false
    property bool upward: true
    property string currentName: ""
    signal picked(int index)
    signal closed
    function sync() {
        currentName = rows.itemAt(currentIndex)?.name ?? "";
    }
    function open() {
        cursor = currentIndex;
        shown = true;
        forceActiveFocus();
    }
    function close() {
        if (!shown)
            return;
        shown = false;
        closed();
    }
    function pick(index: int) {
        currentIndex = index;
        sync();
        picked(index);
        close();
    }
    onCurrentIndexChanged: sync()
    onActiveFocusChanged: if (!activeFocus)
        shown = false
    Keys.onUpPressed: cursor = (cursor + rows.count - 1) % rows.count
    Keys.onDownPressed: cursor = (cursor + 1) % rows.count
    Keys.onReturnPressed: pick(cursor)
    Keys.onEnterPressed: pick(cursor)
    Keys.onSpacePressed: pick(cursor)
    Keys.onEscapePressed: close()
    Keys.onTabPressed: close()

    property real reveal: shown ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.ms(sheet.shown ? 320 : 140)
            easing.type: sheet.shown ? Easing.OutQuart : Easing.InCubic
        }
    }
    width: 340
    height: Math.min(list.height, 6 * 60) + 16
    visible: reveal > 0
    enabled: shown
    opacity: Math.min(1, reveal * 1.6)
    scale: 0.86 + 0.14 * reveal
    transformOrigin: upward ? Item.BottomLeft : Item.Top
    Rectangle {
        anchors.fill: parent
        radius: 32
        color: "#" + theme.surfaceContainerHighest
    }
    Flickable {
        anchors.fill: parent
        anchors.margins: 8
        contentHeight: list.height
        contentY: Math.max(0, Math.min(contentHeight - height, sheet.cursor * 60 - height / 2 + 30))
        interactive: contentHeight > height
        clip: true
        Behavior on contentY {
            NumberAnimation {
                duration: win.ms(200)
                easing.type: Easing.OutCubic
            }
        }
        // One highlight travels between rows.
        Rectangle {
            width: parent.width
            height: 60
            radius: 24
            y: sheet.cursor * 60
            color: "#" + theme.primary
            Behavior on y {
                NumberAnimation {
                    duration: win.ms(260)
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.1
                }
            }
        }
        Column {
            id: list
            width: parent.width
            Repeater {
                id: rows
                model: sheet.model
                onItemAdded: sheet.sync()
                Item {
                    id: row
                    required property int index
                    required property string name
                    readonly property bool current: sheet.cursor === index
                    width: list.width
                    height: 60
                    transform: Translate {
                        y: (sheet.upward ? 1 : -1) * 18 * (1 - sheet.reveal) * Math.min(4, sheet.upward ? rows.count - row.index : row.index + 1)
                    }
                    Text {
                        x: 22
                        width: parent.width - 76
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.family: "Space Grotesk"
                        font.pixelSize: 21
                        font.weight: 550
                        color: row.current ? "#" + theme.value("onPrimary", "603339") : "#" + theme.value("onSurface", "f8e0e1")
                        Behavior on color {
                            ColorAnimation {
                                duration: win.ms(140)
                            }
                        }
                    }
                    Glyph {
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24
                        kind: "check"
                        open: sheet.currentIndex === row.index
                        ink: row.current ? "#" + theme.value("onPrimary", "603339") : "#" + theme.primary
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: sheet.cursor = row.index
                        onClicked: sheet.pick(row.index)
                    }
                }
            }
        }
    }
}
