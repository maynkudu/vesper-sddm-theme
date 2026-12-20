#!/bin/sh
# Converts a GIF or video into a short, silent H.264 loop SDDM can decode cheaply.
# A still image yields one frame, so nothing is published.
set -eu
src=$1
dest=$2
tmp=$(mktemp "$dest.XXXXXX")
trap 'rm -f "$tmp"' EXIT
frames=$(timeout 15 ffprobe -v error -protocol_whitelist file -select_streams v:0 -read_intervals '%+#2' -show_entries frame=pts -of csv=p=0 "$src" | grep -c .) || true
test "${frames:-0}" -gt 1 || exit 0
timeout 900 nice -n 19 ffmpeg -nostdin -v error -y -protocol_whitelist file -i "$src" -t 180 -map 0:v:0 -map_metadata -1 -map_chapters -1 -an \
    -vf "scale='trunc(min(2560,iw)/2)*2':-2:out_color_matrix=bt709:out_range=tv,format=yuv420p" -fpsmax 30 \
    -c:v libx264 -preset fast -crf 20 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -movflags +faststart -f mp4 "$tmp"
test -s "$tmp"
chmod 644 "$tmp"
mv -f "$tmp" "$dest"
