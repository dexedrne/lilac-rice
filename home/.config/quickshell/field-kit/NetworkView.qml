pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import "WifiCredentials.js" as WifiCredentials

Item {
    id: root

    signal modeRequested(string requestedMode)

    property int section: 0
    property var selectedNetwork: null
    property string statusText: ""
    property bool ownsBluetoothDiscovery: false
    property real reveal: 0
    readonly property int maxOrbitItems: 8
    readonly property color ink: "#1b1322"
    readonly property color panelAlt: "#35203f"
    readonly property color card: "#4a2a50"
    readonly property color gold: "#d0a34a"
    readonly property color parchment: "#f0dfb0"
    readonly property color muted: "#b8a88b"
    readonly property var wifiDevice: findWifiDevice()
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powerOn: section === 0
        ? Networking.wifiEnabled
        : adapter !== null && adapter.enabled
    readonly property bool scanning: section === 0
        ? wifiDevice !== null && wifiDevice.scannerEnabled
        : adapter !== null && adapter.discovering
    readonly property var primaryItem: findPrimaryItem()
    readonly property var orbitItems: findOrbitItems()

    function findWifiDevice() {
        const devices = Networking.devices.values;
        for (let index = 0; index < devices.length; ++index) {
            if (devices[index].type === DeviceType.Wifi)
                return devices[index];
        }
        return null;
    }

    function sourceItems() {
        const source = section === 0
            ? (wifiDevice ? wifiDevice.networks.values : [])
            : (adapter ? adapter.devices.values : []);
        const items = [];
        for (let index = 0; index < source.length; ++index)
            items.push(source[index]);
        return items;
    }

    function sortedItems() {
        const items = sourceItems();
        items.sort((left, right) => {
            const connected = Number(right.connected) - Number(left.connected);
            if (connected !== 0)
                return connected;
            if (section === 0)
                return signalPercent(right.signalStrength) - signalPercent(left.signalStrength);
            const paired = Number(right.paired) - Number(left.paired);
            if (paired !== 0)
                return paired;
            return displayName(left).localeCompare(displayName(right));
        });
        return items;
    }

    function findPrimaryItem() {
        const items = sortedItems();
        for (let index = 0; index < items.length; ++index) {
            if (items[index].connected)
                return items[index];
        }
        return null;
    }

    function findOrbitItems() {
        const items = sortedItems();
        const orbit = [];
        for (let index = 0; index < items.length && orbit.length < maxOrbitItems; ++index) {
            if (items[index] !== primaryItem)
                orbit.push(items[index]);
        }
        return orbit;
    }

    function signalPercent(value: real): int {
        return Math.round(value <= 1 ? value * 100 : value);
    }

    function isPskSecurity(security): bool {
        return security === WifiSecurityType.WpaPsk
            || security === WifiSecurityType.Wpa2Psk
            || security === WifiSecurityType.Sae;
    }

    function pskValidationError(network, password: string): string {
        if (!network || !isPskSecurity(network.security))
            return "Unsupported authentication; use nmtui.";
        if (network.security === WifiSecurityType.Sae)
            return WifiCredentials.validSae(password)
                ? ""
                : "WPA3 passwords cannot be empty.";
        return WifiCredentials.validWpaPsk(password)
            ? ""
            : "WPA passwords must be 8–63 characters or 64 hexadecimal digits.";
    }

    function displayName(item): string {
        if (!item)
            return section === 0 ? "No connection" : "No device";
        return item.name || item.deviceName || item.address || "Unknown";
    }

    function detailText(item): string {
        if (!item)
            return scanning ? "SCANNING" : powerOn ? "READY" : "POWERED OFF";
        if (section === 0)
            return signalPercent(item.signalStrength) + "% • "
                + WifiSecurityType.toString(item.security);
        const paired = item.paired ? "PAIRED" : "AVAILABLE";
        return paired + (item.batteryAvailable
            ? " • " + Math.round(item.battery * 100) + "%"
            : "");
    }

    function actionText(item): string {
        if (!item)
            return "";
        if (item.connected)
            return "DISCONNECT";
        if (section === 0)
            return item.known ? "CONNECT" : "JOIN";
        return item.paired ? "CONNECT" : "PAIR";
    }

    function activateNetwork(network): void {
        statusText = "";
        if (network.stateChanging)
            return;
        if (network.connected)
            network.disconnect();
        else if (network.known
                 || network.security === WifiSecurityType.Open
                 || network.security === WifiSecurityType.Owe)
            network.connect();
        else if (isPskSecurity(network.security))
            selectedNetwork = network;
        else
            statusText = "Enterprise/WEP setup is available from network right-click (nmtui).";
    }

    function activateItem(item): void {
        if (!item)
            return;
        if (section === 0) {
            activateNetwork(item);
            return;
        }
        if (item.connected)
            item.disconnect();
        else if (item.paired)
            item.connect();
        else
            item.pair();
    }

    function stopOwnedBluetoothDiscovery(): void {
        btScanTimer.stop();
        if (adapter && ownsBluetoothDiscovery)
            adapter.discovering = false;
        ownsBluetoothDiscovery = false;
    }

    function startBluetoothDiscovery(): void {
        if (!adapter || !adapter.enabled || adapter.discovering)
            return;
        adapter.discovering = true;
        ownsBluetoothDiscovery = true;
        btScanTimer.restart();
    }

    function updateScanning(): void {
        if (wifiDevice)
            wifiDevice.scannerEnabled = section === 0 && Networking.wifiEnabled;
        if (section === 1
                && adapter
                && adapter.state === BluetoothAdapterState.Enabled)
            startBluetoothDiscovery();
        else
            stopOwnedBluetoothDiscovery();
    }

    function setPower(): void {
        statusText = "";
        passwordField.text = "";
        selectedNetwork = null;
        if (section === 0) {
            if (Networking.wifiHardwareEnabled)
                Networking.wifiEnabled = !Networking.wifiEnabled;
        } else if (adapter) {
            if (adapter.enabled)
                stopOwnedBluetoothDiscovery();
            adapter.enabled = !adapter.enabled;
        }
    }

    onSectionChanged: {
        passwordField.text = "";
        selectedNetwork = null;
        statusText = "";
        updateScanning();
        introAnimation.restart();
    }
    onSelectedNetworkChanged: passwordField.text = ""
    onWifiDeviceChanged: updateScanning()
    onAdapterChanged: updateScanning()

    Component.onCompleted: {
        updateScanning();
        introAnimation.restart();
    }
    Component.onDestruction: {
        if (wifiDevice)
            wifiDevice.scannerEnabled = false;
        stopOwnedBluetoothDiscovery();
    }

    Timer {
        id: btScanTimer
        interval: 10000
        onTriggered: root.stopOwnedBluetoothDiscovery()
    }

    Connections {
        target: Networking

        function onWifiEnabledChanged(): void {
            if (root.section === 0)
                root.updateScanning();
        }
    }

    Connections {
        target: root.adapter
        ignoreUnknownSignals: true

        function onStateChanged(): void {
            if (root.section === 1)
                root.updateScanning();
        }
    }

    SequentialAnimation {
        id: introAnimation
        PropertyAction { target: root; property: "reveal"; value: 0 }
        NumberAnimation {
            target: root
            property: "reveal"
            to: 1
            duration: 380
            easing.type: Easing.OutBack
        }
    }

    ScriptModel {
        id: orbitModel
        values: root.orbitItems
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Item {
            id: radarStage
            Layout.fillWidth: true
            Layout.fillHeight: true
            opacity: 0.35 + root.reveal * 0.65
            scale: 0.96 + root.reveal * 0.04

            HoverHandler { id: stageHover }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 80, 650)
                height: 1
                color: root.gold
                opacity: 0.12
            }

            Rectangle {
                anchors.centerIn: parent
                width: 1
                height: Math.min(parent.height - 20, 470)
                color: root.gold
                opacity: 0.12
            }

            Repeater {
                model: [230, 390, 550]

                delegate: Rectangle {
                    required property int index
                    required property int modelData
                    anchors.centerIn: radarStage
                    width: Math.min(modelData, radarStage.width - 60)
                    height: width * 0.62
                    radius: width / 2
                    color: "transparent"
                    border.color: root.gold
                    border.width: 1
                    opacity: 0.16 + index * 0.05
                }
            }

            Item {
                id: sweep
                x: radarStage.width / 2 - width / 2
                y: radarStage.height / 2 - height
                width: 2
                height: Math.min(230, radarStage.height / 2 - 20)
                transformOrigin: Item.Bottom
                opacity: root.scanning ? 0.55 : 0.18

                Rectangle {
                    anchors.fill: parent
                    color: root.gold
                    radius: 1
                }

                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 12000
                    loops: Animation.Infinite
                    running: root.powerOn
                }
            }

            PathView {
                id: orbitView
                anchors.fill: parent
                model: orbitModel
                interactive: false
                pathItemCount: Math.min(count, root.maxOrbitItems)
                cacheItemCount: 1

                path: Path {
                    startX: orbitView.width / 2
                    startY: orbitView.height / 2 - Math.min(215, orbitView.height / 2 - 36)

                    PathAngleArc {
                        centerX: orbitView.width / 2
                        centerY: orbitView.height / 2
                        radiusX: Math.min(330, orbitView.width / 2 - 105)
                        radiusY: Math.min(215, orbitView.height / 2 - 36)
                        startAngle: -90
                        sweepAngle: 360
                    }
                }

                delegate: Rectangle {
                    id: orbitCard
                    required property var modelData
                    width: 184
                    height: 64
                    color: modelData.connected ? "#614021" : root.card
                    border.color: modelData.connected ? root.gold : "#76527c"
                    border.width: modelData.connected ? 2 : 1
                    radius: 7
                    scale: cardHover.hovered ? 1.06 : 1
                    opacity: root.reveal

                    Behavior on scale {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: root.section === 0
                                ? (orbitCard.modelData.connected ? "󰤨" : "󰤥")
                                : (orbitCard.modelData.connected ? "󰂱" : "󰂯")
                            color: root.gold
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 18
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                Layout.fillWidth: true
                                text: root.displayName(orbitCard.modelData)
                                color: root.parchment
                                elide: Text.ElideRight
                                font.family: "JetBrains Mono Nerd Font"
                                font.bold: true
                                font.pixelSize: 11
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.detailText(orbitCard.modelData)
                                color: root.muted
                                elide: Text.ElideRight
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 9
                            }

                            Text {
                                text: root.actionText(orbitCard.modelData)
                                color: root.gold
                                font.family: "JetBrains Mono Nerd Font"
                                font.bold: true
                                font.pixelSize: 8
                            }
                        }
                    }

                    HoverHandler { id: cardHover }
                    TapHandler { onTapped: root.activateItem(orbitCard.modelData) }

                    Connections {
                        target: orbitCard.modelData
                        ignoreUnknownSignals: true

                        function onConnectionFailed(reason): void {
                            root.statusText = "Connection failed: "
                                + ConnectionFailReason.toString(reason);
                        }
                    }
                }

                NumberAnimation on offset {
                    from: 0
                    to: Math.max(1, orbitView.count)
                    duration: 180000
                    loops: Animation.Infinite
                    running: orbitView.count > 1
                        && root.powerOn
                        && !stageHover.hovered
                        && root.selectedNetwork === null
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 180
                height: 180
                radius: 90
                color: "transparent"
                border.color: root.gold
                border.width: 1
                opacity: root.scanning ? 0.5 : 0.18

                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    running: root.powerOn
                    NumberAnimation { to: 1.12; duration: 1200; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 1200; easing.type: Easing.InOutSine }
                }
            }

            Rectangle {
                id: core
                anchors.centerIn: parent
                width: 148
                height: 148
                radius: 74
                color: root.primaryItem ? "#614021" : root.panelAlt
                border.color: root.gold
                border.width: 2

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 20
                    spacing: 3

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.section === 0 ? "󰤨" : "󰂱"
                        color: root.gold
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 28
                    }

                    Text {
                        width: parent.width
                        text: root.displayName(root.primaryItem)
                        color: root.parchment
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        font.family: "JetBrains Mono Nerd Font"
                        font.bold: true
                        font.pixelSize: 11
                    }

                    Text {
                        width: parent.width
                        text: root.detailText(root.primaryItem)
                        color: root.muted
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 9
                    }
                }

                HoverHandler { id: coreHover }
                TapHandler {
                    enabled: root.primaryItem !== null
                    onTapped: root.activateItem(root.primaryItem)
                }

                scale: coreHover.hovered && root.primaryItem ? 1.05 : 1
                Behavior on scale { NumberAnimation { duration: 150 } }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                text: orbitView.count === 0
                    ? (root.scanning ? "SCANNING THE FIELD" : "NO TARGETS IN RANGE")
                    : orbitView.count + " SIGNAL" + (orbitView.count === 1 ? "" : "S") + " IN ORBIT"
                color: root.muted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 9
                font.letterSpacing: 1
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: passwordColumn.implicitHeight + 18
            visible: root.selectedNetwork !== null
            color: root.panelAlt
            border.color: root.gold
            border.width: 1
            radius: 5

            ColumnLayout {
                id: passwordColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    text: root.selectedNetwork
                        ? "Password for " + root.selectedNetwork.name
                        : ""
                    color: root.parchment
                    elide: Text.ElideRight
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                }

                RowLayout {
                    Layout.fillWidth: true

                    TextField {
                        id: passwordField
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        placeholderText: "Wi-Fi password"
                        onAccepted: connectButton.clicked()
                    }

                    Button {
                        id: connectButton
                        text: "Connect"
                        enabled: passwordField.text.length > 0
                        onClicked: {
                            const error = root.pskValidationError(
                                root.selectedNetwork,
                                passwordField.text
                            );
                            if (error.length > 0) {
                                root.statusText = error;
                                return;
                            }
                            const network = root.selectedNetwork;
                            const password = passwordField.text;
                            passwordField.text = "";
                            root.selectedNetwork = null;
                            network.connectWithPsk(password);
                        }
                    }

                    Button {
                        text: "Cancel"
                        onClicked: {
                            passwordField.text = "";
                            root.selectedNetwork = null;
                        }
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.statusText.length > 0
            text: root.statusText
            color: root.gold
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 10
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.minimumHeight: 44
            Layout.maximumHeight: 44
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 150
                Layout.fillHeight: true
                color: root.panelAlt
                border.color: root.scanning ? root.gold : "#76527c"
                border.width: 1
                radius: 22

                Row {
                    anchors.centerIn: parent
                    spacing: 7

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 7
                        height: 7
                        radius: 4
                        color: root.scanning ? root.gold : root.muted

                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            running: root.scanning
                            NumberAnimation { to: 0.25; duration: 650 }
                            NumberAnimation { to: 1; duration: 650 }
                        }
                    }

                    Text {
                        text: root.scanning ? "RADAR ACTIVE" : "RADAR IDLE"
                        color: root.scanning ? root.gold : root.muted
                        font.family: "JetBrains Mono Nerd Font"
                        font.bold: true
                        font.pixelSize: 9
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Rectangle {
                    id: tabBar
                    anchors.centerIn: parent
                    width: 330
                    height: 42
                    radius: 21
                    color: root.panelAlt
                    border.color: root.gold
                    border.width: 1

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: parent.height - 8
                        x: 4 + root.section * width
                        y: 4
                        radius: height / 2
                        color: root.gold

                        Behavior on x {
                            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }
                    }

                    Repeater {
                        model: [
                            { label: "󰤨  WI-FI", mode: "network" },
                            { label: "󰂯  BLUETOOTH", mode: "bluetooth" }
                        ]

                        delegate: Item {
                            required property int index
                            required property var modelData
                            x: index * tabBar.width / 2
                            width: tabBar.width / 2
                            height: tabBar.height

                            Text {
                                anchors.centerIn: parent
                                text: parent.modelData.label
                                color: root.section === parent.index ? root.ink : root.parchment
                                font.family: "JetBrains Mono Nerd Font"
                                font.bold: true
                                font.pixelSize: 10
                                font.letterSpacing: 1
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.section = parent.index;
                                    root.modeRequested(parent.modelData.mode);
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 150
                Layout.fillHeight: true
                color: powerHover.hovered ? "#614021" : root.panelAlt
                border.color: root.gold
                border.width: 1
                radius: 22

                Text {
                    anchors.centerIn: parent
                    text: (root.powerOn ? "󰐥  ON" : "󰐦  OFF")
                        + (root.section === 0 ? "  WI-FI" : "  BT")
                    color: root.powerOn ? root.gold : root.muted
                    font.family: "JetBrains Mono Nerd Font"
                    font.bold: true
                    font.pixelSize: 9
                }

                HoverHandler { id: powerHover }
                TapHandler { onTapped: root.setPower() }
            }
        }
    }
}
