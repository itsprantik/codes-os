// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import "components"

// Dynamic Island / notch.
// Behaviour inspired by the MIT-licensed "Dynamic Island for Windows" Windhawk
// mod. This QML is an original implementation.
Item {
    id: island

    // ---- look ----
    property bool notch: false              // false = floating pill, true = notch flush with the top edge
    property color accent: "#4cc9f0"
    readonly property color bg: "#08080a"
    readonly property color edge: "#1e1e22"
    readonly property color secondary: "#9b9ba5"

    // ---- driven by the shell ----
    property bool fullscreen: false         // a fullscreen app is in front
    property bool revealInFullscreen: false // user forced the island visible
    readonly property bool hiddenNow: fullscreen && !revealInFullscreen

    // ---- interaction ----
    property bool expanded: false           // pointer is over the island
    property bool pinned: false             // double-click toggles
    readonly property bool showExpanded: (expanded || pinned) && !hiddenNow

    // ---- alert state (filled in by Part B) ----
    property bool alertActive: false
    property string alertGlyph: "bell"
    property string alertLabel: ""
    property string alertText: ""
    property real alertProgress: -1         // < 0 = no progress bar
    readonly property bool showAlert: alertActive && !showExpanded && !hiddenNow

    // ---- clock ----
    property var now: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: island.now = new Date()
    }

    // Digits are measured as zeros, so the pill doesn't change width as the time changes.
    TextMetrics {
        id: clockMetrics
        font.pixelSize: 13
        font.weight: Font.DemiBold
        text: Qt.formatTime(island.now, "h:mm").replace(/[0-9]/g, "0")
    }

    // ---- size (spring animated) ----
    readonly property real collapsedW: Math.max(72, clockMetrics.width + 28)
    readonly property real targetW: hiddenNow ? 0 : (showExpanded ? 380 : (showAlert ? 300 : collapsedW))
    readonly property real targetH: hiddenNow ? 0 : (showExpanded ? 184 : (showAlert ? 54 : 32))

    property real animW: targetW
    property real animH: targetH
    Behavior on animW { SpringAnimation { spring: 4; damping: 0.32; epsilon: 0.25 } }
    Behavior on animH { SpringAnimation { spring: 4; damping: 0.32; epsilon: 0.25 } }

    // Clamped, because a spring can overshoot below zero while collapsing.
    width: Math.max(0, animW)
    height: Math.max(0, animH)
    visible: width > 1 && height > 1

    onFullscreenChanged: if (!fullscreen) revealInFullscreen = false

        Timer {
        id: alertTimer
        interval: 1800
        onTriggered: island.alertActive = false
    }

    // Level alerts (volume, brightness): icon, label, percent and a bar.
    function showLevel(label, glyph, fraction) {
        alertGlyph = glyph
        alertLabel = label
        alertProgress = Math.max(0, Math.min(1, fraction))
        alertText = Math.round(alertProgress * 100) + "%"
        alertActive = true
        alertTimer.interval = 1800
        alertTimer.restart()
    }

    // Notification alerts: icon, app name and one line of text, no bar.
    function showNotice(app, body) {
        alertGlyph = "bell"
        alertLabel = app
        alertText = body
        alertProgress = -1
        alertActive = true
        alertTimer.interval = 4000
        alertTimer.restart()
    }

    // ---- shape ----
    Rectangle {
        anchors.fill: parent
        color: island.bg
        border.width: 1
        border.color: island.edge
        radius: island.notch ? 20 : Math.min(height / 2, 30)
        topLeftRadius: island.notch ? 0 : radius
        topRightRadius: island.notch ? 0 : radius
    }

    // ---- collapsed content: the clock ----
    Item {
        anchors.fill: parent
        opacity: island.showAlert ? 0 : Math.max(0, Math.min(1, (70 - island.height) / 30))
        visible: opacity > 0.01

        Text {
            anchors.centerIn: parent
            text: Qt.formatTime(island.now, "h:mm")
            color: "white"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }

        // ---- alert content ----
    Item {
        anchors.fill: parent
        opacity: island.showAlert ? Math.max(0, Math.min(1, (island.height - 40) / 10)) : 0
        visible: opacity > 0.01

        Rectangle {
            x: 14
            y: (parent.height - height) / 2
            width: 38
            height: 38
            radius: 13
            color: "#26ffffff"

            Glyph {
                anchors.centerIn: parent
                width: 20
                height: 20
                name: island.alertGlyph
            }
        }

        Text {
            x: 66
            y: parent.height / 2 - 17
            width: parent.width - 66 - 64
            text: island.alertLabel
            color: island.secondary
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        // Percent (level alerts only)
        Text {
            visible: island.alertProgress >= 0
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: parent.height / 2 - 17
            text: island.alertText
            color: "white"
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }

        // Bar (level alerts only)
        Rectangle {
            visible: island.alertProgress >= 0
            x: 66
            y: parent.height / 2 + 7
            width: parent.width - 66 - 14
            height: 5
            radius: 2.5
            color: "#26ffffff"

            Rectangle {
                width: parent.width * Math.max(0, island.alertProgress)
                height: parent.height
                radius: parent.radius
                color: island.accent
            }
        }

        // Notification text (no bar)
        Text {
            visible: island.alertProgress < 0
            x: 66
            y: parent.height / 2 - 3
            width: parent.width - 66 - 14
            text: island.alertText
            color: "white"
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }

    // ===== PART C: expanded content goes here =====

    // ---- interaction ----
    HoverHandler {
        onHoveredChanged: {
            if (hovered) {
                collapseTimer.stop()
                island.expanded = true
            } else {
                collapseTimer.restart()
            }
        }
    }
    Timer {
        id: collapseTimer
        interval: 220
        onTriggered: island.expanded = false
    }
    TapHandler {
        onDoubleTapped: island.pinned = !island.pinned
    }
}