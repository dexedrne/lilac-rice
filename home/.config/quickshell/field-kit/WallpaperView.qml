pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property var wallpapers: []
    property string currentPath: ""
    property string statusText: ""
    readonly property color panelAlt: "#35203f"
    readonly property color card: "#4a2a50"
    readonly property color gold: "#d0a34a"
    readonly property color parchment: "#f0dfb0"
    readonly property color muted: "#b8a88b"

    function loadWallpapers(): void {
        if (!listProcess.running) {
            statusText = "Loading wallpaper library…";
            listProcess.running = true;
        }
    }

    function consumeList(raw: string): void {
        try {
            const payload = JSON.parse(raw.trim());
            if (!payload.ok) {
                statusText = payload.error || "Could not load wallpapers";
                return;
            }
            wallpapers = payload.items;
            currentPath = payload.current || "";
            statusText = wallpapers.length + " wallpapers";
            let selected = 0;
            for (let index = 0; index < wallpapers.length; ++index) {
                if (wallpapers[index].path === currentPath) {
                    selected = index;
                    break;
                }
            }
            wallpaperList.currentIndex = selected;
            wallpaperList.positionViewAtIndex(selected, ListView.Center);
        } catch (error) {
            statusText = "Could not read wallpaper library";
        }
    }

    function applySelected(): void {
        if (applyProcess.running
                || wallpaperList.currentIndex < 0
                || wallpaperList.currentIndex >= wallpapers.length)
            return;
        const selected = wallpapers[wallpaperList.currentIndex];
        statusText = "Applying " + selected.name + "…";
        applyProcess.command = [
            "/usr/bin/python3",
            Quickshell.shellPath("backend.py"),
            "apply-wallpaper",
            selected.path
        ];
        applyProcess.running = true;
    }

    function step(amount: int): void {
        if (wallpapers.length === 0)
            return;
        let next = wallpaperList.currentIndex + amount;
        if (next < 0)
            next = wallpapers.length - 1;
        if (next >= wallpapers.length)
            next = 0;
        wallpaperList.currentIndex = next;
        wallpaperList.positionViewAtIndex(next, ListView.Center);
    }

    Component.onCompleted: loadWallpapers()

    Process {
        id: listProcess
        command: ["/usr/bin/python3", Quickshell.shellPath("backend.py"), "wallpapers"]

        stdout: StdioCollector {
            onStreamFinished: root.consumeList(this.text)
        }
    }

    Process {
        id: applyProcess

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const payload = JSON.parse(this.text.trim());
                    if (payload.ok) {
                        root.currentPath = payload.path;
                        root.statusText = "Applied. Wallust colors are refreshing.";
                    } else {
                        root.statusText = payload.error || "Wallpaper failed";
                    }
                } catch (error) {
                    root.statusText = "Wallpaper command failed";
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: "WALLPAPER GALLERY"
                    color: root.gold
                    font.family: "JetBrains Mono Nerd Font"
                    font.bold: true
                    font.pixelSize: 13
                    font.letterSpacing: 1
                }

                Text {
                    text: root.statusText
                    color: root.muted
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                }
            }

            Button {
                text: "Reload"
                enabled: !listProcess.running
                onClicked: root.loadWallpapers()
            }
        }

        ListView {
            id: wallpaperList
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: ListView.Horizontal
            model: root.wallpapers
            clip: true
            spacing: 14
            cacheBuffer: 500
            snapMode: ListView.SnapToItem
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: width * 0.14
            preferredHighlightEnd: width * 0.86
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                required property int index
                required property var modelData
                width: wallpaperList.width * 0.72
                height: wallpaperList.height - 12
                color: root.card
                border.color: ListView.isCurrentItem ? root.gold : "#76527c"
                border.width: ListView.isCurrentItem ? 2 : 1
                radius: 5
                scale: ListView.isCurrentItem ? 1.0 : 0.91
                opacity: ListView.isCurrentItem ? 1.0 : 0.62

                Behavior on scale { NumberAnimation { duration: 150 } }
                Behavior on opacity { NumberAnimation { duration: 150 } }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 7

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: root.panelAlt
                        radius: 3
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: modelData.uri
                            asynchronous: true
                            cache: false
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 760
                            sourceSize.height: 480
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: "transparent"
                            border.color: root.currentPath === modelData.path ? root.gold : "transparent"
                            border.width: 3
                            radius: 3
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: root.parchment
                            elide: Text.ElideMiddle
                            font.family: "JetBrains Mono Nerd Font"
                            font.bold: true
                            font.pixelSize: 12
                        }

                        Text {
                            visible: root.currentPath === modelData.path
                            text: "CURRENT"
                            color: root.gold
                            font.family: "JetBrains Mono Nerd Font"
                            font.bold: true
                            font.pixelSize: 10
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        wallpaperList.currentIndex = parent.index;
                        wallpaperList.positionViewAtIndex(parent.index, ListView.Center);
                    }
                    onDoubleClicked: {
                        wallpaperList.currentIndex = parent.index;
                        root.applySelected();
                    }
                }
            }

            ScrollBar.horizontal: ScrollBar {}
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "‹ Previous"
                enabled: root.wallpapers.length > 0 && !applyProcess.running
                onClicked: root.step(-1)
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.wallpapers.length > 0
                    ? (wallpaperList.currentIndex + 1) + " / " + root.wallpapers.length
                    : "0 / 0"
                color: root.muted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
            }

            Button {
                text: applyProcess.running ? "Applying…" : "Apply wallpaper"
                enabled: root.wallpapers.length > 0 && !applyProcess.running
                onClicked: root.applySelected()
            }

            Button {
                text: "Next ›"
                enabled: root.wallpapers.length > 0 && !applyProcess.running
                onClicked: root.step(1)
            }
        }

        Text {
            Layout.fillWidth: true
            text: "Double-click also applies. Your original Super+W Rofi picker remains available."
            color: root.muted
            horizontalAlignment: Text.AlignHCenter
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 10
        }
    }
}
