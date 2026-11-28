// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

// One list row: icon, name and kind (as in the search panel reference).
Item {
    id: row
    property string name: ""
    property color tint: "#3b82f6"
    property string kind: "App"

    height: 44

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#1fffffff"
        visible: hover.containsMouse
    }

    AppTile {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        name: row.name
        color: row.tint
    }

    Column {
        x: 52
        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: row.name
            color: "white"
            font.pixelSize: 13
        }
        Text {
            text: row.kind
            color: "#99ffffff"
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
    }
}