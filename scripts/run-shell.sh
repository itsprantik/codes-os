#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Prantik Mandal
# Starts the CODES OS shell with the Bibata cursor theme.
export XCURSOR_THEME=Bibata-Modern-Classic
export XCURSOR_SIZE=32
cd "$(dirname "$0")/.." || exit 1
exec qml6 shell/Main.qml