// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Prantik Mandal

import QtQuick

// Base "glass" surface: translucent dark fill + thin light border.
// No blur, so it is cheap on integrated graphics.
Rectangle {
    color: "#8c14161e"
    radius: 16
    border.width: 1
    border.color: "#24ffffff"
}