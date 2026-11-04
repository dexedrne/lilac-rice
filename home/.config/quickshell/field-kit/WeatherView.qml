pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property var weatherData: null
    property string errorText: ""
    readonly property color panelAlt: "#35203f"
    readonly property color card: "#4a2a50"
    readonly property color gold: "#d0a34a"
    readonly property color parchment: "#f0dfb0"
    readonly property color muted: "#b8a88b"

    function iconFor(code: int): string {
        if (code === 0)
            return "☀";
        if (code <= 3)
            return "󰖐";
        if (code === 45 || code === 48)
            return "󰖑";
        if (code >= 71 && code <= 86)
            return "󰼶";
        if (code >= 95)
            return "󰙾";
        return "󰖗";
    }

    function refresh(): void {
        if (!weatherProcess.running) {
            errorText = "";
            weatherProcess.running = true;
        }
    }

    function consume(raw: string): void {
        try {
            const payload = JSON.parse(raw.trim());
            if (!payload.ok) {
                errorText = payload.error || "Weather unavailable";
                return;
            }
            weatherData = payload;
        } catch (error) {
            errorText = "Could not read forecast data";
        }
    }

    Component.onCompleted: refresh()

    Process {
        id: weatherProcess
        command: ["/usr/bin/python3", Quickshell.shellPath("backend.py"), "weather"]

        stdout: StdioCollector {
            onStreamFinished: root.consume(this.text)
        }

        onExited: function(exitCode) {
            if (exitCode !== 0 && root.errorText.length === 0)
                root.errorText = "Forecast command failed";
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
                    text: "FIVE-DAY FORECAST"
                    color: root.gold
                    font.family: "JetBrains Mono Nerd Font"
                    font.bold: true
                    font.pixelSize: 13
                    font.letterSpacing: 1
                }

                Text {
                    text: root.weatherData
                        ? root.weatherData.location + (root.weatherData.stale ? " • cached" : "")
                        : "Forecast"
                    color: root.muted
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                }
            }

            Button {
                text: weatherProcess.running ? "Loading…" : "Refresh"
                enabled: !weatherProcess.running
                onClicked: root.refresh()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 174
            color: root.panelAlt
            border.color: root.gold
            border.width: 1
            radius: 4

            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 20

                Text {
                    text: root.weatherData ? root.iconFor(root.weatherData.current.code) : "󰖐"
                    color: root.gold
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 60
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.weatherData ? root.weatherData.current.temperature + (root.weatherData.units ? root.weatherData.units.t : "°") : "--°"
                        color: root.parchment
                        font.family: "JetBrains Mono Nerd Font"
                        font.bold: true
                        font.pixelSize: 40
                    }

                    Text {
                        text: root.weatherData ? root.weatherData.current.description : "Waiting for forecast"
                        color: root.gold
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 15
                    }

                    Text {
                        text: root.weatherData
                            ? "Feels " + root.weatherData.current.apparent + "°  •  "
                                + root.weatherData.current.humidity + "% humidity  •  "
                                + root.weatherData.current.wind + " " + (root.weatherData.units ? root.weatherData.units.w : "")
                            : ""
                        color: root.muted
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 11
                    }
                }
            }

            BusyIndicator {
                anchors.centerIn: parent
                running: weatherProcess.running && root.weatherData === null
                visible: running
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 7

            Repeater {
                model: root.weatherData ? root.weatherData.daily : []

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: root.card
                    border.color: "#76527c"
                    border.width: 1
                    radius: 4

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.weekday.toUpperCase()
                            color: root.gold
                            font.family: "JetBrains Mono Nerd Font"
                            font.bold: true
                            font.pixelSize: 12
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: root.iconFor(modelData.code)
                            color: root.parchment
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 28
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.high + "° / " + modelData.low + "°"
                            color: root.parchment
                            font.family: "JetBrains Mono Nerd Font"
                            font.bold: true
                            font.pixelSize: 12
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: modelData.description
                            color: root.muted
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            wrapMode: Text.WordWrap
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 9
                        }
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.errorText.length > 0
            text: root.errorText
            color: "#f38ba8"
            wrapMode: Text.Wrap
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 11
        }
    }
}
