// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick
import QtQuick.Shapes

// Simple line icons drawn from SVG paths on a 24x24 grid.
Item {
    id: g

    property string name: ""
    property color color: "white"
    property bool filled: false
    property real strokeWidth: 1.8

    implicitWidth: 24
    implicitHeight: 24

    readonly property var paths: ({
        "wifi": "M2 8.8a15 15 0 0 1 20 0 M5 12.5a10 10 0 0 1 14 0 M8.5 16a5 5 0 0 1 7 0 M12 19.5h.01",
        "bluetooth": "M7 7l10 10-5 5V2l5 5L7 17",
        "radio": "M12 12h.01 M8 8a5.7 5.7 0 0 0 0 8 M16 8a5.7 5.7 0 0 1 0 8 M5 5a10 10 0 0 0 0 14 M19 5a10 10 0 0 1 0 14",
        "moon": "M12 3a6 6 0 0 0 9 9 a9 9 0 1 1 -9 -9 z",
        "list": "M3 5h7v5H3z M3 14h7v5H3z M14 6h7 M14 10h7 M14 15h7 M14 19h7",
        "cast": "M2 8V6a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-6 M2 12a9 9 0 0 1 8 8 M2 16a5 5 0 0 1 4 4 M2 20h.01",
        "sun": "M12 8a4 4 0 1 0 0 8 a4 4 0 1 0 0 -8 z M12 2v2 M12 20v2 M4.9 4.9l1.4 1.4 M17.7 17.7l1.4 1.4 M2 12h2 M20 12h2 M4.9 19.1l1.4-1.4 M17.7 6.3l1.4-1.4",
        "volume": "M11 5L6 9H2v6h4l5 4z M15.5 8.5a5 5 0 0 1 0 7 M19 5a10 10 0 0 1 0 14",
        "contrast": "M12 3a9 9 0 1 0 0 18 a9 9 0 1 0 0 -18 z M12 3v18",
        "calculator": "M6 3h12a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z M8 6h8v3H8z M8 13h.01 M12 13h.01 M16 13h.01 M8 17h.01 M12 17h.01 M16 17h.01",
        "timer": "M10 2h4 M12 14l3-3 M12 6a8 8 0 1 0 0 16 a8 8 0 1 0 0 -16 z",
        "camera": "M4 7h3l2-3h6l2 3h3a1 1 0 0 1 1 1v11a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1z M12 10a4 4 0 1 0 0 8 a4 4 0 1 0 0 -8 z",
        "skipback": "M19 20L9 12l10-8z M5 19V5",
        "skipforward": "M5 4l10 8-10 8z M19 5v14",
        "play": "M6 4l14 8-14 8z",
        "pause": "M6 4h4v16H6z M14 4h4v16h-4z",
        "bell": "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9 M10.3 21a1.94 1.94 0 0 0 3.4 0"
    })

    Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        transform: Scale {
            xScale: g.width / 24
            yScale: g.height / 24
        }

        ShapePath {
            strokeColor: g.color
            strokeWidth: g.strokeWidth
            fillColor: g.filled ? g.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: g.paths[g.name] ? g.paths[g.name] : "" }
        }
    }
}