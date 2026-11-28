// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import "components"

GlassPanel {
    id: launcher
    radius: 22
    width: 560
    height: 560

    property bool open: false

    opacity: open ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 150 } }

    onOpenChanged: {
        if (open) {
            search.text = ""
            search.forceActiveFocus()
        }
    }

    // Placeholder list until a real app service (Rust) exists.
    readonly property var apps: [
        { name: "Files",    tint: "#3b82f6" },
        { name: "Terminal", tint: "#16a34a" },
        { name: "Code",     tint: "#6366f1" },
        { name: "Browser",  tint: "#f59e0b" },
        { name: "Settings", tint: "#64748b" },
        { name: "Git",      tint: "#ef4444" },
        { name: "Music",    tint: "#ec4899" },
        { name: "Notes",    tint: "#14b8a6" }
    ]

    readonly property string query: search.text.trim().toLowerCase()
    readonly property var results: apps.filter(function (a) {
        return a.name.toLowerCase().indexOf(query) !== -1
    })

    // Search box
    Rectangle {
        x: 20
        y: 20
        width: parent.width - 40
        height: 40
        radius: 12
        color: "#26ffffff"

        TextInput {
            id: search
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            verticalAlignment: TextInput.AlignVCenter
            color: "white"
            font.pixelSize: 14
            clip: true
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            visible: search.text === ""
            text: "Search for apps, settings and documents"
            color: "#80ffffff"
            font.pixelSize: 14
        }
    }

    // Browse view: pinned grid + all apps
    Item {
        visible: launcher.query === ""
        x: 20
        y: 80
        width: parent.width - 40
        height: 400

        Text {
            text: "Pinned"
            color: "white"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Grid {
            y: 28
            columns: 4
            rowSpacing: 12

            Repeater {
                model: launcher.apps

                Item {
                    width: 130
                    height: 76

                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: "#1fffffff"
                        visible: cell.containsMouse
                    }
                    AppTile {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 4
                        width: 48
                        height: 48
                        name: modelData.name
                        color: modelData.tint
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 58
                        text: modelData.name
                        color: "#e6ffffff"
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: cell
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }
            }
        }

        Text {
            y: 212
            text: "All apps"
            color: "white"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Column {
            y: 240

            Repeater {
                model: launcher.apps.slice(0, 3)
                AppRow {
                    width: 520
                    name: modelData.name
                    tint: modelData.tint
                }
            }
        }
    }

    // Search view: results list
    Item {
        visible: launcher.query !== ""
        x: 20
        y: 80
        width: parent.width - 40
        height: 400

        Text {
            text: "Results"
            color: "white"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Column {
            y: 28

            Repeater {
                model: launcher.results
                AppRow {
                    width: 520
                    name: modelData.name
                    tint: modelData.tint
                }
            }
        }

        Text {
            y: 28
            visible: launcher.results.length === 0
            text: "No results"
            color: "#99ffffff"
            font.pixelSize: 13
        }
    }

    // Footer: divider, user, power
    Rectangle {
        y: parent.height - 60
        width: parent.width
        height: 1
        color: "#1fffffff"
    }

    AppTile {
        x: 20
        y: parent.height - 46
        width: 32
        height: 32
        radius: 16
        name: "User"
        color: "#475569"
    }
    Text {
        x: 62
        y: parent.height - 38
        text: "User"
        color: "white"
        font.pixelSize: 13
    }

    Rectangle {
        x: parent.width - 84
        y: parent.height - 46
        width: 64
        height: 32
        radius: 10
        color: "#26ffffff"

        Text {
            anchors.centerIn: parent
            text: "Power"
            color: "white"
            font.pixelSize: 12
        }
    }
}