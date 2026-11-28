// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

// Dropdown / context menu panel.
// items: [{ label: "Text", disabled: false }, { divider: true }, ...]
GlassPanel {
    id: panel

    property var items: []
    signal activated(string label)

    radius: 10
    color: "#cc262626"
    implicitWidth: 230
    implicitHeight: col.height + 12

    Column {
        id: col
        x: 6
        y: 6
        width: panel.width - 12

        Repeater {
            model: panel.items

            Item {
                width: col.width
                height: modelData.divider ? 9 : 24

                Rectangle {
                    visible: modelData.divider === true
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: "#26ffffff"
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 5
                    color: "#0a84ff"
                    visible: hit.containsMouse
                }

                Text {
                    visible: !modelData.divider
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label ? modelData.label : ""
                    color: modelData.disabled ? "#66ffffff" : "white"
                    font.pixelSize: 13
                }

                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !modelData.divider && !modelData.disabled
                    onClicked: panel.activated(modelData.label)
                }
            }
        }
    }
}