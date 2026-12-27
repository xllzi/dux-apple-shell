pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.Common
import qs.Services

Loader {
    id: root

    required property real radius
    property real bottomRadius: radius
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: bottomRadius
    property real bottomRightRadius: bottomRadius
    property bool shown: true

    anchors.fill: parent
    active: shown && visible && BlurService.borderWidth > 0 && Theme.glassEdge.a > 0

    sourceComponent: Shape {
        id: rim
        preferredRendererType: Shape.CurveRenderer
        readonly property real inset: Math.min(Theme.outlineWidthFocused, width / 2, height / 2)
        readonly property color edge: Theme.glassEdge
        readonly property color light: Theme.blend(edge, Theme.withAlpha(Theme.contrastLight, edge.a), Theme.glassEdgeReflectance)
        readonly property color shade: Theme.blend(edge, Theme.withAlpha(Theme.contrastDark, edge.a), Theme.glassEdgeReflectance)

        ShapePath {
            strokeWidth: -1
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x2: rim.width
                y2: rim.height
                GradientStop { position: 0; color: rim.light }
                GradientStop { position: 0.45; color: rim.edge }
                GradientStop { position: 0.75; color: rim.shade }
                GradientStop { position: 1; color: rim.light }
            }
            PathRectangle {
                width: rim.width
                height: rim.height
                topLeftRadius: root.topLeftRadius
                topRightRadius: root.topRightRadius
                bottomLeftRadius: root.bottomLeftRadius
                bottomRightRadius: root.bottomRightRadius
            }
            PathRectangle {
                x: rim.inset
                y: rim.inset
                width: rim.width - rim.inset * 2
                height: rim.height - rim.inset * 2
                topLeftRadius: Math.max(0, root.topLeftRadius - rim.inset)
                topRightRadius: Math.max(0, root.topRightRadius - rim.inset)
                bottomLeftRadius: Math.max(0, root.bottomLeftRadius - rim.inset)
                bottomRightRadius: Math.max(0, root.bottomRightRadius - rim.inset)
            }
        }
    }
}
