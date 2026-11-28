// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import "components"

// Control Centre, ported from the web prototype's ControlCenter.tsx.
// Toggles and sliders are UI state only for now. They become real
// (Wi-Fi, Bluetooth, volume, brightness) once the backend exists.
Item {
    id: cc

    property bool open: false
    property bool wifi: true
    property bool bluetooth: true
    property bool airdrop: true
    property bool focusMode: false
    property real brightness: 1.0   // 0.3 .. 1.0
    property real volume: 0.7       // 0 .. 1

    signal appRequested(string key)

    readonly property real colW: 76.5
    readonly property real gap: 10

    // x position of a 60px round tile centred in column c
    function colX(c) {
        return c * (colW + gap) + (colW - 60) / 2
    }

    width: 336
    height: 446
    opacity: open ? 1 : 0
    scale: open ? 1 : 0.95
    visible: opacity > 0
    transformOrigin: Item.TopRight

    Behavior on opacity { NumberAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    // ---- building blocks ----

    component Glass: Rectangle {
        color: "#24ffffff"
        border.width: 1
        border.color: "#33ffffff"
    }

    component RoundTile: Item {
        id: rt
        property string icon: ""
        property bool on: false
        signal clicked()

        width: 60
        height: 60

        Glass { anchors.fill: parent; radius: 30; visible: !rt.on }
        Rectangle { anchors.fill: parent; radius: 30; color: "white"; visible: rt.on }
        Glyph {
            anchors.centerIn: parent
            width: 22
            height: 22
            name: rt.icon
            color: rt.on ? "#0a84ff" : "white"
        }
        MouseArea { anchors.fill: parent; onClicked: rt.clicked() }
    }

    component PillTile: Item {
        id: pt
        property string icon: ""
        property string label: ""
        property string sub: ""
        property bool on: false
        signal clicked()

        width: 163
        height: 60

        Glass { anchors.fill: parent; radius: 30 }

        Rectangle {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            width: 42
            height: 42
            radius: 21
            color: pt.on ? "white" : "#33ffffff"

            Glyph {
                anchors.centerIn: parent
                width: 20
                height: 20
                name: pt.icon
                color: pt.on ? "#0a84ff" : "white"
            }
        }

        Column {
            x: 61
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: pt.label
                color: "white"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Text {
                visible: pt.sub !== ""
                text: pt.sub
                color: "#99ffffff"
                font.pixelSize: 11
            }
        }

        MouseArea { anchors.fill: parent; onClicked: pt.clicked() }
    }

    component LevelSlider: Item {
        id: ls
        property string label: ""
        property string leftIcon: ""
        property string rightIcon: ""
        property real value: 0
        property real min: 0
        signal moved(real v)

        readonly property real pct: (value - min) / (1 - min)

        width: 336
        height: 60

        Glass { anchors.fill: parent; radius: 24 }

        Text {
            x: 14
            y: 8
            text: ls.label
            color: "white"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        Glyph { x: 14; y: 32.5; width: 13; height: 13; name: ls.leftIcon; color: "white" }
        Glyph { x: ls.width - 30; y: 31; width: 16; height: 16; name: ls.rightIcon; color: "white" }

        Item {
            id: track
            x: 35
            y: 28
            width: 263
            height: 22

            Rectangle { anchors.fill: parent; radius: 11; color: "#47ffffff" }
            Rectangle { width: thumb.x + 22; height: 22; radius: 11; color: "white" }
            Rectangle {
                id: thumb
                x: ls.pct * (track.width - 22)
                width: 22
                height: 22
                radius: 11
                color: "white"
            }

            MouseArea {
                anchors.fill: parent

                function setFrom(mx) {
                    var p = Math.max(0, Math.min(1, (mx - 11) / (track.width - 22)))
                    ls.moved(ls.min + p * (1 - ls.min))
                }

                onPressed: function (mouse) { setFrom(mouse.x) }
                onPositionChanged: function (mouse) { if (pressed) setFrom(mouse.x) }
            }
        }
    }

    // ---- layout: 4 columns x 6 rows of 60px, 10px gaps ----

    PillTile {
        x: 0
        y: 0
        icon: "wifi"
        label: "Wi-Fi"
        sub: cc.wifi ? "Home" : "Off"
        on: cc.wifi
        onClicked: cc.wifi = !cc.wifi
    }

    // Now playing (placeholder until media control exists)
    Item {
        x: 2 * (cc.colW + cc.gap)
        y: 0
        width: 163
        height: 130

        Glass { anchors.fill: parent; radius: 28 }

        Rectangle {
            x: 12
            y: 12
            width: 44
            height: 44
            radius: 8
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#fa233b" }
                GradientStop { position: 1.0; color: "#ff8a9a" }
            }
        }
        Text {
            x: 12
            y: 64
            text: "Not Playing"
            color: "white"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            x: 12
            y: 80
            text: "Music"
            color: "#99ffffff"
            font.pixelSize: 11
        }
        Glyph { x: 32.5; y: 100; width: 18; height: 18; name: "skipback"; filled: true }
        Glyph { x: 70.5; y: 98; width: 22; height: 22; name: "play"; filled: true }
        Glyph { x: 112.5; y: 100; width: 18; height: 18; name: "skipforward"; filled: true }
    }

    RoundTile {
        x: cc.colX(0)
        y: 70
        icon: "bluetooth"
        on: cc.bluetooth
        onClicked: cc.bluetooth = !cc.bluetooth
    }
    RoundTile {
        x: cc.colX(1)
        y: 70
        icon: "radio"
        on: cc.airdrop
        onClicked: cc.airdrop = !cc.airdrop
    }

    PillTile {
        x: 0
        y: 140
        icon: "moon"
        label: "Focus"
        on: cc.focusMode
        onClicked: cc.focusMode = !cc.focusMode
    }
    RoundTile { x: cc.colX(2); y: 140; icon: "list" }
    RoundTile { x: cc.colX(3); y: 140; icon: "cast" }

    LevelSlider {
        y: 210
        label: "Display"
        leftIcon: "sun"
        rightIcon: "sun"
        min: 0.3
        value: cc.brightness
        onMoved: function (v) { cc.brightness = v }
    }
    LevelSlider {
        y: 280
        label: "Sound"
        leftIcon: "volume"
        rightIcon: "volume"
        value: cc.volume
        onMoved: function (v) { cc.volume = v }
    }

    RoundTile { x: cc.colX(0); y: 350; icon: "contrast" }
    RoundTile { x: cc.colX(1); y: 350; icon: "calculator"; onClicked: cc.appRequested("calculator") }
    RoundTile { x: cc.colX(2); y: 350; icon: "timer"; onClicked: cc.appRequested("clock") }
    RoundTile { x: cc.colX(3); y: 350; icon: "camera" }

    Glass {
        x: (cc.width - width) / 2
        y: 422
        width: editLabel.implicitWidth + 28
        height: 24
        radius: 12

        Text {
            id: editLabel
            anchors.centerIn: parent
            text: "Edit Controls"
            color: "white"
            font.pixelSize: 11
            font.weight: Font.Medium
        }
    }
}