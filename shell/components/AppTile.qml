// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

// Placeholder app icon: colored rounded square with the app's initial,
// or a short `glyph` such as ">_". Real icons come later.
Rectangle {
    id: tile
    property string name: ""
    property string glyph: ""

    radius: width * 0.27

    Text {
        anchors.centerIn: parent
        text: tile.glyph !== "" ? tile.glyph : tile.name.charAt(0)
        color: "white"
        font.family: tile.glyph !== "" ? "monospace" : Qt.application.font.family
        font.pixelSize: tile.glyph !== "" ? tile.width * 0.3 : tile.width * 0.45
        font.weight: Font.DemiBold
    }
}