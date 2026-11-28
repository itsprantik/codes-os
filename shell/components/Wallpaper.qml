// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

Item {
    id: root

    // Picture chosen by the user. Empty = built-in gradient.
    property url source: ""
    readonly property bool hasImage: source.toString() !== ""

    Rectangle {
        anchors.fill: parent
        visible: !root.hasImage
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#10124a" }
            GradientStop { position: 0.55; color: "#5b1a6b" }
            GradientStop { position: 1.0; color: "#c2294e" }
        }
    }

    Image {
        anchors.fill: parent
        visible: root.hasImage
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}   