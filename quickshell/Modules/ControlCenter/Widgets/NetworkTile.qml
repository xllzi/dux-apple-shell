import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Network
import "../../../Common/QmlUtils.js" as QmlUtils

CcTile {
    id: root

    readonly property string status: NetworkService.networkStatus
    readonly property string linkType: {
        if (status === "wifi" && !NetworkService.wifiConnected)
            return "disconnected";
        if (status !== "vpn")
            return status;
        if (NetworkService.ethernetConnected)
            return "ethernet";
        if (NetworkService.cellularConnected)
            return "cellular";
        return NetworkService.wifiConnected ? "wifi" : "disconnected";
    }
    readonly property bool wifiConnecting: NetworkService.isConnecting && !NetworkService.ethernetConnected

    iconBlinking: NetworkService.isWifiConnecting
    iconName: {
        if (NetworkService.wifiToggling)
            return "sync";
        if (wifiConnecting)
            return NetworkService.wifiSignalIcon;
        switch (linkType) {
        case "ethernet":
            return "settings_ethernet";
        case "cellular":
            return "network_cell";
        case "wifi":
            return NetworkService.wifiSignalIcon;
        default:
            return NetworkService.wifiEnabled ? "wifi_find" : "wifi_off";
        }
    }
    title: {
        if (NetworkService.wifiToggling)
            return NetworkService.wifiEnabled ? I18n.tr("Disabling Wi-Fi...", "network status") : I18n.tr("Enabling Wi-Fi...", "network status");
        if (wifiConnecting)
            return NetworkService.connectingSSID || I18n.tr("Connecting...", "network status");
        switch (linkType) {
        case "ethernet":
            return I18n.tr("Ethernet", "network status");
        case "cellular":
            return I18n.tr("Cellular", "network status");
        case "wifi":
            return NetworkService.currentWifiSSID || I18n.tr("Wi-Fi", "wireless network, page and section title");
        }
        return NetworkService.wifiEnabled ? I18n.tr("Not connected", "network status") : I18n.tr("Wi-Fi is off", "network status");
    }
    subtitle: {
        if (NetworkService.wifiToggling)
            return I18n.tr("Please wait...", "network status");
        if (wifiConnecting)
            return I18n.tr("Connecting...", "network status");
        const signal = NetworkService.wifiSignalStrength > 0 ? NetworkService.wifiSignalStrength + "%" : I18n.tr("Connected", "network status");
        switch (linkType) {
        case "ethernet":
            return I18n.tr("Connected", "network status");
        case "cellular":
            return NetworkService.cellularIP || I18n.tr("Connected", "network status");
        case "wifi":
            return signal;
        }
        return NetworkService.wifiEnabled ? I18n.tr("Select network", "network status") : "";
    }
    active: !NetworkService.wifiToggling && (accentActive || (status !== "vpn" && NetworkService.wifiEnabled))
    accentActive: linkType === "ethernet" || linkType === "cellular" || linkType === "wifi"
    showExpand: true
    available: widgetDef?.enabled ?? true

    onClicked: {
        if (status === "ethernet" || status === "cellular" || NetworkService.wifiToggling)
            return;
        NetworkService.toggleWifiRadio();
    }
    expandedContent: Component {
        CcTileActions {
            readonly property var pins: QmlUtils.normalizePinList((CacheData.wifiNetworkPins || {}).preferredWifi)
            readonly property var networks: {
                if (!NetworkService.wifiEnabled)
                    return [];
                return (NetworkService.wifiNetworks || []).filter(network => network.ssid).slice().sort((a, b) => {
                    const aPin = pins.indexOf(a.ssid);
                    const bPin = pins.indexOf(b.ssid);
                    if (aPin !== bPin)
                        return (aPin < 0 ? Infinity : aPin) - (bPin < 0 ? Infinity : bPin);
                    const current = NetworkService.currentWifiSSID;
                    if ((a.ssid === current) !== (b.ssid === current))
                        return a.ssid === current ? -1 : 1;
                    return (b.signal || 0) - (a.signal || 0);
                });
            }
            actions: networks.map(network => ({
                        text: network.ssid,
                        icon: "wifi",
                        active: NetworkService.wifiConnected && network.ssid === NetworkService.currentWifiSSID,
                        enabled: !NetworkService.wifiToggling && !(NetworkService.isWifiConnecting && NetworkService.connectingSSID === network.ssid),
                        trigger: () => WifiConnectionActions.connectToNetwork(network, {
                                connected: NetworkService.wifiConnected && network.ssid === NetworkService.currentWifiSSID
                            })
                    })).concat([
                {
                    text: I18n.tr("Select network", "network status"),
                    icon: "wifi_find",
                    trigger: () => root.expandClicked()
                }
            ])
        }
    }
}
