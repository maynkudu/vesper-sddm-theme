#!/bin/sh
set -eu
cd "$(dirname "$0")"
target=${DESTDIR:-}/usr/share/sddm/themes/vesper
install -d -m755 "$target"
for file in Main.qml MaskRow.qml Plain.qml Video.qml Gif.qml Glyph.qml Blob.qml Chip.qml Pill.qml Sheet.qml Confirm.qml defaults.ini theme.conf metadata.desktop dusk.png; do
    install -m644 "theme/$file" "$target/$file"
done
