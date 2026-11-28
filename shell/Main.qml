// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import QtQuick.Window
import "components"

Window {
    id: root
    width: 1280
    height: 720
    visible: true
    title: "CODES OS"
    color: "black"

    property bool launcherOpen: false
    property bool controlCenterOpen: false
    // Simulated until real compositor-side detection exists (F10 toggles it).
    property bool fullscreenApp: false

    function closeAll() {
        launcherOpen = false
        controlCenterOpen = false
    }

    Wallpaper {
        anchors.fill: parent
    }

    // Simulated fullscreen app
    Rectangle {
        anchors.fill: parent
        visible: root.fullscreenApp
        color: "#0b0b10"

        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            text: "Fullscreen app (simulated)\nF10 to exit  ·  Ctrl+Alt+D shows the island"
            color: "#66ffffff"
            font.pixelSize: 16
        }
    }

    // Click anywhere outside an open panel to close it
    MouseArea {
        anchors.fill: parent
        enabled: root.launcherOpen || root.controlCenterOpen
        onClicked: root.closeAll()
    }

    Shortcut { sequence: "Escape"; onActivated: root.closeAll() }
    Shortcut {
        sequence: "F10"
        onActivated: {
            root.closeAll()
            root.fullscreenApp = !root.fullscreenApp
        }
    }
    Shortcut { sequence: "F8"; onActivated: island.notch = !island.notch }
        Shortcut {
        sequence: "F9"
        onActivated: island.showNotice("Files", "Download finished: report.pdf")
    }

    // The Control Centre sliders surface in the island, like the Windows mod does.
    Connections {
        target: cc
        function onBrightnessChanged() {
            island.showLevel("Brightness", "sun", (cc.brightness - 0.3) / 0.7)
        }
        function onVolumeChanged() {
            island.showLevel("Sound", "volume", cc.volume)
        }
    }
    Shortcut {
        sequence: "Ctrl+Alt+D"
        onActivated: {
            if (root.fullscreenApp)
                island.revealInFullscreen = !island.revealInFullscreen
        }
    }

    TopBar {
        visible: !root.fullscreenApp
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        wifiConnected: cc.wifi
        controlCenterOpen: root.controlCenterOpen
        onMenuAction: function (label) { console.log("menu:", label) }
        onControlCenterToggled: {
            root.launcherOpen = false
            root.controlCenterOpen = !root.controlCenterOpen
        }
    }

    Island {
        id: island
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: island.notch ? 0 : 4
        fullscreen: root.fullscreenApp
    }

    Launcher {
        open: root.launcherOpen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: dock.top
        anchors.bottomMargin: 12
    }

    Dock {
        id: dock
        visible: !root.fullscreenApp
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        onLauncherRequested: {
            root.controlCenterOpen = false
            root.launcherOpen = !root.launcherOpen
        }
        onAppRequested: function (key) { console.log("launch:", key) }
    }

    ControlCenter {
        id: cc
        open: root.controlCenterOpen
        anchors.top: parent.top
        anchors.topMargin: 36
        anchors.right: parent.right
        anchors.rightMargin: 8
        onAppRequested: function (key) { console.log("launch:", key) }
    }

    // Brightness: software dimming for now (real brightness comes with the backend)
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: (1 - cc.brightness) * 0.8
    }
}