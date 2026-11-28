// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import "components"

// Magnifying dock, ported from the web prototype's Dock.tsx:
// icons grow with a cosine falloff near the pointer, and neighbours are
// pushed apart. Launching a not-yet-running app plays a bounce.
GlassPanel {
    id: dock

    signal launcherRequested()
    signal appRequested(string key)

    readonly property int base: 54
    readonly property int gap: 8
    readonly property real maxScale: 1.7
    readonly property real range: 140

    // Keys of apps that are currently running (a dot is shown under them).
    property var running: []

    readonly property var entries: [
        { key: "launcher", title: "Launcher", tint: "#ec4899" },
        { key: "files",    title: "Files",    tint: "#3b82f6" },
        { key: "terminal", title: "Terminal", tint: "#262626", glyph: ">_" },
        { key: "code",     title: "Code",     tint: "#1f6fc0", glyph: "</>" },
        { key: "browser",  title: "Browser",  tint: "#f59e0b" },
        { key: "settings", title: "Settings", tint: "#64748b" },
        { key: "trash",    title: "Trash",    tint: "#52525b" }
    ]

    // Filled in while the pointer moves over the dock.
    property var scales: []
    property var offsets: []
    property real total: 0
    property int hovered: -1

    function slotX(i) {
        // 10px side padding; the last slot (Trash) sits after a divider.
        return 10 + i * (base + gap) + (i === entries.length - 1 ? 17 : 0)
    }
    function baseWidth() {
        return slotX(entries.length - 1) + base + 10
    }

    function track(mx) {
        var rel = mx - width / 2
        var s = [], ex = [], tot = 0, nearest = 0, nd = 1e9
        for (var i = 0; i < entries.length; i++) {
            var d = Math.abs(rel - (slotX(i) + base / 2 - baseWidth() / 2))
            if (d < nd) { nd = d; nearest = i }
            var sc = d < range
                ? 1 + (maxScale - 1) * Math.pow(Math.cos(d / range * Math.PI / 2), 2)
                : 1
            s.push(sc)
            ex.push((sc - 1) * base)
            tot += (sc - 1) * base
        }
        var o = [], run = 0
        for (var j = 0; j < ex.length; j++) {
            o.push(run + ex[j] / 2 - tot / 2)
            run += ex[j]
        }
        scales = s
        offsets = o
        total = tot
        hovered = nearest
    }

    function reset() {
        scales = []
        offsets = []
        total = 0
        hovered = -1
    }

    radius: 26
    color: "#26ffffff"
    border.color: "#40ffffff"
    width: baseWidth() + total
    height: base + 16

    HoverHandler {
        onPointChanged: dock.track(point.position.x)
        onHoveredChanged: if (!hovered) dock.reset()
    }

    // Divider before the last entry
    Rectangle {
        x: dock.slotX(dock.entries.length - 1) - 13 + dock.total / 2
        y: 13
        width: 1
        height: 44
        color: "#4dffffff"
    }

    Repeater {
        model: dock.entries

        Item {
            id: slot
            property real lift: 0
            readonly property real s: dock.scales[index] || 1
            readonly property real off: dock.offsets[index] || 0

            x: dock.slotX(index) + dock.total / 2
            y: 8
            width: dock.base
            height: dock.base

            // Name tooltip
            GlassPanel {
                visible: dock.hovered === index && slot.s > 1.2
                radius: 6
                color: "#cc262626"
                width: tip.implicitWidth + 24
                height: 24
                x: dock.base / 2 - width / 2 + slot.off
                y: dock.base - dock.base * slot.s - 10 - height

                Text {
                    id: tip
                    anchors.centerIn: parent
                    text: modelData.title
                    color: "white"
                    font.pixelSize: 12
                }
            }

            Item {
                id: icon
                width: dock.base
                height: dock.base
                x: slot.off
                y: slot.lift
                transformOrigin: Item.Bottom
                scale: slot.s

                Behavior on scale { NumberAnimation { duration: 75; easing.type: Easing.OutQuad } }
                Behavior on x { NumberAnimation { duration: 75; easing.type: Easing.OutQuad } }

                AppTile {
                    anchors.fill: parent
                    radius: 12
                    name: modelData.title
                    glyph: modelData.glyph ? modelData.glyph : ""
                    color: modelData.tint
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.key === "launcher") {
                            dock.launcherRequested()
                        } else {
                            if (dock.running.indexOf(modelData.key) === -1)
                                bounce.start()
                            dock.appRequested(modelData.key)
                        }
                    }
                }
            }

            // "Running" dot
            Rectangle {
                visible: dock.running.indexOf(modelData.key) !== -1
                x: dock.base / 2 - 2 + slot.off
                y: dock.base + 2
                width: 4
                height: 4
                radius: 2
                color: "#d9ffffff"
            }

            SequentialAnimation {
                id: bounce
                NumberAnimation { target: slot; property: "lift"; to: -22; duration: 270; easing.type: Easing.OutQuad }
                NumberAnimation { target: slot; property: "lift"; to: 0; duration: 225; easing.type: Easing.InQuad }
                NumberAnimation { target: slot; property: "lift"; to: -10; duration: 180; easing.type: Easing.OutQuad }
                NumberAnimation { target: slot; property: "lift"; to: 0; duration: 225; easing.type: Easing.InQuad }
            }
        }
    }
}