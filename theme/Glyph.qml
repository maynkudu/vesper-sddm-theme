import QtQuick
import QtQuick.Shapes

// Filled icons drawn on a 24-unit grid. Each one acts out its meaning when
// `active` turns on or play() is called. `hole` is the colour behind the icon.
Item {
    id: g
    property string kind
    property color ink: "white"
    property color hole: "black"
    property bool active: false
    property bool open: false
    // 0 to 1 while active, for poses that hold. `beat` runs 0 to 1 once per play().
    property real pose: active || open ? 1 : 0
    property real beat: 1
    readonly property real pulse: Math.sin(Math.PI * beat)
    function play() {
        if (!win.reduced)
            once.restart();
    }
    onActiveChanged: if (active)
        play()
    Behavior on pose {
        NumberAnimation {
            duration: win.ms(420)
            easing.type: Easing.OutBack
            easing.overshoot: 1.4
        }
    }
    NumberAnimation {
        id: once
        target: g
        property: "beat"
        from: 0
        to: 1
        duration: g.kind === "lock" ? 260 : 680
        easing.type: Easing.InOutCubic
    }
    implicitWidth: 28
    implicitHeight: 28

    component Arc: Shape {
        property real r
        property real from
        property real sweep
        property real thick: 3
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: g.ink
            strokeWidth: thick
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: 12
                centerY: 12
                radiusX: r
                radiusY: r
                startAngle: from
                sweepAngle: sweep
            }
        }
    }

    Item {
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: g.width / 24
        Loader {
            sourceComponent: ({
                    power: power,
                    restart: restart,
                    keyboard: keyboard,
                    session: session,
                    lock: lock,
                    chevron: chevron,
                    check: check
                })[g.kind]
        }
    }

    // The bar presses down and the ring closes around it.
    Component {
        id: power
        Item {
            Rectangle {
                x: 12 - width / 2
                y: 13 - height / 2
                width: 7 + 4 * g.pulse
                height: width
                radius: width / 2
                color: g.ink
                opacity: 0.35
            }
            Arc {
                y: 1
                r: 8
                from: -50 - 40 * g.pulse
                sweep: 280 + 80 * g.pulse
            }
            Rectangle {
                x: 10.4
                y: 1.5 + 5 * g.pulse
                width: 3.2
                height: 10.5 - 2 * g.pulse
                radius: 1.6
                color: g.ink
            }
        }
    }
    // One full turn, with the hub swelling as it passes.
    Component {
        id: restart
        Item {
            width: 24
            height: 24
            Item {
                width: 24
                height: 24
                rotation: 360 * (g.beat === 1 ? 0 : g.beat)
                Arc {
                    r: 7.6
                    from: 30
                    sweep: 285
                }
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: g.ink
                        strokeWidth: 1.4
                        joinStyle: ShapePath.RoundJoin
                        fillColor: g.ink
                        PathSvg {
                            path: "M20.6 11.6 L20.9 4.6 L14 9.2 Z"
                        }
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 4.4 + 3 * g.pulse
                height: width
                radius: width / 2
                color: g.ink
                opacity: 0.45
            }
        }
    }
    // A wave of key presses runs left to right.
    Component {
        id: keyboard
        Item {
            Rectangle {
                x: 1
                y: 4.5
                width: 22
                height: 15
                radius: 4.5
                color: g.ink
            }
            Repeater {
                model: 8
                Rectangle {
                    required property int index
                    readonly property real press: Math.max(0, 1 - Math.abs(g.beat * 1.6 - 0.3 - (index % 4) * 0.3) / 0.3) * (g.beat < 1 ? 1 : 0)
                    x: 4 + (index % 4) * 4.4
                    y: (index < 4 ? 7.4 : 11.1) + 1.1 * press
                    width: 2.8
                    height: 2.5 - 0.9 * press
                    radius: 0.9
                    color: g.hole
                }
            }
            Rectangle {
                x: 12 - width / 2
                y: 15
                width: 8 + 4 * g.pose
                height: 2.2
                radius: 1.1
                color: g.hole
            }
        }
    }
    // Tiled windows trade places, like a tiling compositor changing layout.
    Component {
        id: session
        Item {
            Rectangle {
                x: 2 + 9 * g.pose
                y: 3
                width: 11
                height: 18
                radius: 3.2
                color: g.ink
            }
            Rectangle {
                x: 15 - 13 * g.pose
                y: 3
                width: 7
                height: 11 - 4 * g.pose
                radius: 2.6
                color: g.ink
                opacity: 0.6
            }
            Rectangle {
                x: 15 - 13 * g.pose
                y: 16 - 4 * g.pose
                width: 7
                height: 5 + 4 * g.pose
                radius: 2.5
                color: g.ink
                opacity: 0.6
            }
        }
    }
    // The shackle hops on each key press and swings clear while signing in.
    Component {
        id: lock
        Item {
            Item {
                y: -1.8 * g.pulse - 2.4 * g.pose
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: g.ink
                        strokeWidth: 2.8
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg {
                            path: "M7.6 12 V7.4 a4.4 4.4 0 0 1 8.8 0 V12"
                        }
                    }
                }
            }
            Rectangle {
                x: 3.5
                y: 10 + 0.8 * g.pulse
                width: 17
                height: 12.5
                radius: 4.2
                color: g.ink
            }
            Rectangle {
                x: 10.6
                y: 13.6 + 0.8 * g.pulse
                width: 2.8
                height: 5.2
                radius: 1.4
                color: g.hole
            }
        }
    }
    // Both halves rotate through flat to point the other way.
    Component {
        id: chevron
        Item {
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    readonly property real side: index ? 1 : -1
                    x: 12 + side * 3.1 - width / 2
                    y: 12 - height / 2
                    width: 9.4
                    height: 3.2
                    radius: 1.6
                    color: g.ink
                    rotation: side * -42 * (1 - 2 * g.pose)
                }
            }
        }
    }
    Component {
        id: check
        Item {
            scale: g.pose
            transformOrigin: Item.Center
            width: 24
            height: 24
            Shape {
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: g.ink
                    strokeWidth: 3.4
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg {
                        path: "M5.5 12.8 L10 17 L18.5 7.8"
                    }
                }
            }
        }
    }
}
