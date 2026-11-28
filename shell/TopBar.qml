// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Window
import "components"

// Menu bar, ported from the web prototype's MenuBar.tsx.
GlassPanel {
    id: bar
    height: 28
    radius: 0
    border.width: 0
    color: "#1a000000"

    property string activeTitle: "Files"
    property real batteryLevel: 1.0   // placeholder until the backend exists
    property bool wifiConnected: true // placeholder until the backend exists
    property bool controlCenterOpen: false

    signal menuAction(string label)
    signal controlCenterToggled()

    // ---- small building blocks (Qt 6 inline components) ----

    component BarButton: Item {
        id: btn
        property string text: ""
        property bool bold: false
        signal clicked()

        implicitWidth: label.implicitWidth + 20
        implicitHeight: 24

        Rectangle {
            anchors.fill: parent
            radius: 4
            color: "#26ffffff"
            visible: hover.containsMouse
        }
        Text {
            id: label
            anchors.centerIn: parent
            text: btn.text
            color: "white"
            font.pixelSize: 13
            font.weight: btn.bold ? Font.Bold : Font.Normal
        }
        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            onClicked: btn.clicked()
        }
    }

    component BatteryIcon: Item {
        property real level: 1
        implicitWidth: 27
        implicitHeight: 13

        Rectangle {
            width: 24
            height: 13
            radius: 3.5
            color: "transparent"
            border.width: 1
            border.color: "#80ffffff"
        }
        Rectangle {
            x: 2
            y: 2
            width: 20 * parent.level
            height: 9
            radius: 2
            color: "white"
        }
        Rectangle {
            x: 25
            y: 4.5
            width: 1.5
            height: 4
            radius: 0.75
            color: "#80ffffff"
        }
    }

    component WifiIcon: Item {
        property bool connected: true
        implicitWidth: 17
        implicitHeight: 13
        opacity: connected ? 1 : 0.4

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "white"
                strokeWidth: 1.6
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg {
                    path: "M1.5 4.6a10 10 0 0 1 14 0 M4 7.3a6.4 6.4 0 0 1 9 0 M6.5 10a2.8 2.8 0 0 1 4 0"
                }
            }
        }
        Rectangle {
            x: 7.5
            y: 10.5
            width: 2
            height: 2
            radius: 1
            color: "white"
        }
    }

    component SearchIcon: Item {
        implicitWidth: 14
        implicitHeight: 14

        Rectangle {
            x: 1
            y: 1
            width: 9
            height: 9
            radius: 4.5
            color: "transparent"
            border.width: 1.6
            border.color: "white"
        }
        Rectangle {
            x: 8.6
            y: 8
            width: 5
            height: 1.6
            radius: 0.8
            color: "white"
            rotation: 45
            transformOrigin: Item.Left
        }
    }

    component ControlCenterIcon: Item {
        implicitWidth: 16
        implicitHeight: 14

        Rectangle {
            x: 0.5
            y: 0.5
            width: 15
            height: 5.5
            radius: 2.75
            color: "transparent"
            border.width: 1
            border.color: "white"
        }
        Rectangle {
            x: 10.5
            y: 1.9
            width: 3
            height: 3
            radius: 1.5
            color: "white"
        }
        Rectangle {
            x: 0.5
            y: 8
            width: 15
            height: 5.5
            radius: 2.75
            color: "transparent"
            border.width: 1
            border.color: "white"
        }
        Rectangle {
            x: 2.5
            y: 9.4
            width: 3
            height: 3
            radius: 1.5
            color: "white"
        }
    }

    // ---- left side: logo menu, active app title, menu titles ----
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Item {
            id: logoButton
            implicitWidth: 36
            implicitHeight: 24

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: "#26ffffff"
                visible: logoHover.containsMouse || sysMenu.visible
            }

                        Image {
                anchors.centerIn: parent
                source: "assets/codes-os-emblem-white.svg"
                width: 23
                height: 18
                sourceSize.width: width * Screen.devicePixelRatio
                sourceSize.height: height * Screen.devicePixelRatio
            }

            MouseArea {
                id: logoHover
                anchors.fill: parent
                hoverEnabled: true
                onClicked: sysMenu.open()
            }

            Popup {
                id: sysMenu
                y: logoButton.height + 1
                padding: 0
                background: Item { }

                contentItem: MenuPanel {
                    items: [
                        { label: "About CODES OS" },
                        { label: "About the Creator…" },
                        { divider: true },
                        { label: "System Settings…" },
                        { divider: true },
                        { label: "Restart…" },
                        { label: "Shut Down…" },
                        { divider: true },
                        { label: "Log Out…" }
                    ]
                    onActivated: function (label) {
                        sysMenu.close()
                        bar.menuAction(label)
                    }
                }
            }
        }

        BarButton {
            text: bar.activeTitle
            bold: true
        }

        Repeater {
            model: ["File", "Edit", "View", "Window", "Help"]
            BarButton { text: modelData }
        }
    }

    // ---- right side: status icons and clock ----
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        BatteryIcon { level: bar.batteryLevel }
        WifiIcon { connected: bar.wifiConnected }
        SearchIcon { }

        Item {
            implicitWidth: 28
            implicitHeight: 20

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: bar.controlCenterOpen ? "#4dffffff" : "#26ffffff"
                visible: bar.controlCenterOpen || ccHover.containsMouse
            }
            ControlCenterIcon {
                anchors.centerIn: parent
            }
            MouseArea {
                id: ccHover
                anchors.fill: parent
                hoverEnabled: true
                onClicked: bar.controlCenterToggled()
            }
        }

        Text {
            id: clock
            color: "white"
            font.pixelSize: 13
            font.weight: Font.Medium
            text: Qt.formatDateTime(new Date(), "ddd MMM d  h:mm AP")

            Timer {
                interval: 15000
                running: true
                repeat: true
                onTriggered: clock.text = Qt.formatDateTime(new Date(), "ddd MMM d  h:mm AP")
            }
        }
    }
}