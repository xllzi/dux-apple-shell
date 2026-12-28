import QtQuick
import qs.Common
import "../../../DCommon/Common/Contrast.js" as Contrast

CcTile {
    id: root

    readonly property string action: widgetData?.id ?? ""
    readonly property bool finishing: action === "edit" && (host?.editMode ?? false)

    toggle: false
    tooltips: !finishing
    iconName: finishing ? "check" : widgetDef?.icon ?? ""
    title: finishing ? I18n.tr("Finish") : widgetDef?.text ?? ""
    restIconColor: {
        if (action !== "power")
            return inactiveContent;
        if (!glassActive || !Theme.lightSurfaces)
            return Theme.error;
        // Budget for hover over a dark backdrop without sampling the desktop.
        const background = Qt.tint(Qt.tint(Theme.glassInk, Theme.glassSurface), bodyColor);
        return Contrast.subtleTint(inactiveContent, Theme.error, background, 1);
    }

    onClicked: {
        switch (action) {
        case "lock":
            host?.lockRequested();
            return;
        case "power":
            host?.powerRequested();
            return;
        case "settings":
            host?.settingsRequested();
            return;
        case "edit":
            host?.editRequested();
            return;
        }
    }
}
