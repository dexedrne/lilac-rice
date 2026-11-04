pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "PanelGeometry.js" as PanelGeometry

ShellRoot {
    id: root

    property bool panelOpen: false
    property string mode: "network"
    readonly property color ink: "#1b1322"
    readonly property color panel: "#f21f1628"
    readonly property color panelAlt: "#35203f"
    readonly property color gold: "#d0a34a"
    readonly property color parchment: "#f0dfb0"
    readonly property color muted: "#b8a88b"

    function isNetworkMode(value: string): bool {
        return value === "network" || value === "bluetooth";
    }

    function validMode(value: string): bool {
        return isNetworkMode(value) || value === "weather" || value === "wallpaper";
    }

    function modeSelected(value: string): bool {
        return mode === value || (value === "network" && mode === "bluetooth");
    }

    function selectMode(value: string): void {
        if (validMode(value))
            mode = value;
    }

    PersistentProperties {
        id: panelPosition
        reloadableId: "field-kit-position"

        property real top: 42
        property real right: 12
    }

    IpcHandler {
        target: "companion"

        function open(requestedMode: string): void {
            if (!root.validMode(requestedMode))
                return;
            root.mode = requestedMode;
            root.panelOpen = true;
        }

        function toggle(requestedMode: string): void {
            if (!root.validMode(requestedMode))
                return;
            if (root.panelOpen && root.mode === requestedMode)
                root.panelOpen = false;
            else {
                root.mode = requestedMode;
                root.panelOpen = true;
            }
        }

        function close(): void {
            root.panelOpen = false;
        }
    }

    LazyLoader {
        active: root.panelOpen

        PanelWindow {
            id: window
            readonly property real desiredWidth: root.isNetworkMode(root.mode)
                ? 920
                : root.mode === "wallpaper" ? 960 : 560
            readonly property real desiredHeight: root.isNetworkMode(root.mode)
                ? 700
                : root.mode === "wallpaper" ? 690 : 640
            implicitWidth: PanelGeometry.fitSize(
                desiredWidth,
                screen ? screen.width : desiredWidth
            )
            implicitHeight: PanelGeometry.fitSize(
                desiredHeight,
                screen ? screen.height : desiredHeight
            )
            color: "transparent"

            function clampToScreen(): void {
                if (!screen)
                    return;
                panelPosition.right = PanelGeometry.clampOffset(
                    panelPosition.right,
                    screen.width,
                    implicitWidth
                );
                panelPosition.top = PanelGeometry.clampOffset(
                    panelPosition.top,
                    screen.height,
                    implicitHeight
                );
            }

            function moveBy(dx: real, dy: real): void {
                if (!screen)
                    return;
                panelPosition.right = PanelGeometry.dragRight(
                    panelPosition.right,
                    dx,
                    screen.width,
                    implicitWidth
                );
                panelPosition.top = PanelGeometry.dragTop(
                    panelPosition.top,
                    dy,
                    screen.height,
                    implicitHeight
                );
            }

            function syncNetworkSection(): void {
                if (contentLoader.item && root.isNetworkMode(root.mode))
                    contentLoader.item.section = root.mode === "bluetooth" ? 1 : 0;
            }

            onImplicitWidthChanged: clampToScreen()
            onImplicitHeightChanged: clampToScreen()
            onScreenChanged: clampToScreen()

            anchors {
                top: true
                right: true
            }

            margins {
                top: Math.round(panelPosition.top)
                right: Math.round(panelPosition.right)
            }

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "field-kit"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            Connections {
                target: window.screen

                function onGeometryChanged(): void {
                    window.clampToScreen();
                }
            }

            Rectangle {
                anchors.fill: parent
                color: root.panel
                border.color: root.gold
                border.width: 2
                radius: 6
                focus: true

                Keys.onEscapePressed: root.panelOpen = false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Item {
                            id: dragHandle
                            Layout.fillWidth: true
                            implicitHeight: 34

                            Column {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 0

                                Text {
                                    text: "FIELD KIT"
                                    color: root.gold
                                    font.family: "JetBrains Mono Nerd Font"
                                    font.bold: true
                                    font.pixelSize: 18
                                    font.letterSpacing: 2
                                }

                                Text {
                                    text: "drag • connections • forecast • wallpapers"
                                    color: root.muted
                                    font.family: "JetBrains Mono Nerd Font"
                                    font.pixelSize: 10
                                }
                            }

                            HoverHandler {
                                id: dragHover
                                cursorShape: Qt.SizeAllCursor
                            }

                            DragHandler {
                                id: panelDrag
                                target: null
                                acceptedButtons: Qt.LeftButton
                                dragThreshold: 0
                                cursorShape: Qt.SizeAllCursor

                                onTranslationChanged: delta => {
                                    window.moveBy(delta.x, delta.y);
                                }
                            }

                            ToolTip.visible: dragHover.hovered && !panelDrag.active
                            ToolTip.text: "Drag panel"
                        }

                        Repeater {
                            model: [
                                { key: "network", icon: "󰤨", tip: "Connections" },
                                { key: "weather", icon: "󰖐", tip: "Forecast" },
                                { key: "wallpaper", icon: "󰸉", tip: "Wallpapers" }
                            ]

                            delegate: Rectangle {
                                required property var modelData
                                implicitWidth: 42
                                implicitHeight: 34
                                color: root.modeSelected(modelData.key) ? root.gold : root.panelAlt
                                border.color: root.gold
                                border.width: 1
                                radius: 3

                                Text {
                                    anchors.centerIn: parent
                                    text: parent.modelData.icon
                                    color: root.modeSelected(parent.modelData.key) ? root.ink : root.parchment
                                    font.family: "JetBrains Mono Nerd Font"
                                    font.pixelSize: 17
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.selectMode(parent.modelData.key)
                                }

                                ToolTip.visible: modeMouse.containsMouse
                                ToolTip.text: modelData.tip

                                MouseArea {
                                    id: modeMouse
                                    anchors.fill: parent
                                    acceptedButtons: Qt.NoButton
                                    hoverEnabled: true
                                }
                            }
                        }

                        Rectangle {
                            implicitWidth: 34
                            implicitHeight: 34
                            color: closeMouse.containsMouse ? "#762738" : root.panelAlt
                            border.color: root.gold
                            border.width: 1
                            radius: 3

                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                color: root.parchment
                                font.pixelSize: 22
                            }

                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.panelOpen = false
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: root.gold
                        opacity: 0.55
                    }

                    Loader {
                        id: contentLoader
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        source: root.isNetworkMode(root.mode)
                            ? "NetworkView.qml"
                            : root.mode === "weather"
                                ? "WeatherView.qml"
                                : "WallpaperView.qml"
                        onLoaded: window.syncNetworkSection()
                    }

                    Connections {
                        target: root

                        function onModeChanged(): void {
                            window.syncNetworkSection();
                            window.clampToScreen();
                        }
                    }

                    Connections {
                        target: contentLoader.item
                        ignoreUnknownSignals: true

                        function onModeRequested(requestedMode: string): void {
                            root.selectMode(requestedMode);
                        }
                    }
                }
            }
        }
    }
}
