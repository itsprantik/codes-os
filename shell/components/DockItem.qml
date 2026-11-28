// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

// One dock icon. Placeholder tile for now; real app icons come later
// from an open-licensed icon set.
Item {
    id: item
    property string name: ""
    property color tint: "#3b82f6"
    signal clicked()

    width: 44
    height: 44

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: item.tint
        transformOrigin: Item.Bottom
        scale: mouse.containsMouse ? 1.3 : 1.0

        Behavior on scale {
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Text {
            anchors.centerIn: parent
            text: item.name.charAt(0)
            color: "white"
            font.pixelSize: 20
            font.weight: Font.DemiBold
        }
    }

    // Name label above the hovered tile
    GlassPanel {
        visible: mouse.containsMouse
        radius: 8
        width: label.implicitWidth + 16
        height: 24
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 20

        Text {
            id: label
            anchors.centerIn: parent
            text: item.name
            color: "white"
            font.pixelSize: 12
        }
    }

        MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: item.clicked()
    }
}