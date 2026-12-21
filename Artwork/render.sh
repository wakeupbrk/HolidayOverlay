#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
swift Draw.swift
icons=$(mktemp -d)/HolidayOverlay.iconset
mkdir "$icons"
for n in 16 32 128 256 512; do
  sips -z "$n" "$n" Icon.png --out "$icons/icon_${n}x${n}.png" >/dev/null
  sips -z "$((2*n))" "$((2*n))" Icon.png --out "$icons/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o HolidayOverlay.icns
