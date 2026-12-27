pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Wayland
import qs.Common

DIdleSurface {
    id: root

    readonly property alias hostItem: hostItem
    readonly property color surfaceColor: {
        if (!active || SettingsData.tooltipSurfaceColor !== "default")
            return Theme.tooltipSurface;
        // Custom content such as the clock also draws with Theme.tooltipText.
        const base = Theme.isLightColor(Theme.tooltipText) ? Theme.contrastDark : Theme.contrastLight;
        return Theme.withAlpha(base, Theme.glassSurface.a);
    }

    kind: "tooltip"
    active: hostItem.children.length > 0

    WlrLayershell.namespace: "dms:tooltip"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: (blurLoader.item as WindowBlur)?.effectiveRegion ?? null

    Loader {
        id: blurLoader
        active: root.active && root.surfaceColor.a < 1
        sourceComponent: WindowBlur {
            targetWindow: root
            applyToWindow: false
            surfaceColor: root.surfaceColor
            extraRegions: {
                const regions = [];
                for (const tip of hostItem.children)
                    regions.push(tip.blurRegion);
                return regions;
            }
        }
    }

    Item {
        id: hostItem
        anchors.fill: parent
    }
}
