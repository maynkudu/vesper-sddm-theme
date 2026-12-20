import QtQuick
import M3Shapes

// Circle that morphs into a Material shape. Chip.qml uses a plain circle without M3Shapes.
MaterialShape {
    property string kind
    property real amount
    anchors.fill: parent
    implicitSize: 44
    fromShape: MaterialShape.Circle
    toShape: ({
            power: MaterialShape.SoftBurst,
            restart: MaterialShape.Cookie9Sided,
            keyboard: MaterialShape.Cookie4Sided,
            session: MaterialShape.Clover4Leaf
        })[kind] ?? MaterialShape.Cookie6Sided
    morphProgress: amount
    rotation: 45 * amount
}
