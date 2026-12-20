#!/bin/sh
set -eu
src=$1
dest=$2
tmp=$(mktemp "$dest.XXXXXX")
trap 'rm -f "$tmp"' EXIT
test -f "$src"
timeout 15 ffmpeg -nostdin -v error -y -protocol_whitelist file -i "$src" -map 0:v:0 -map_metadata -1 -vf "thumbnail=12,scale='min(2560,iw)':-2" -frames:v 1 -c:v png -f image2 -update 1 "$tmp"
test -s "$tmp"
identify -quiet -format '%m' "png:$tmp" | grep -qx PNG
chmod 644 "$tmp"
mv -f "$tmp" "$dest"
