#!/bin/bash
# Builds (if needed) and launches Holiday Overlay. Pass --rebuild to force a fresh build.
set -euo pipefail
cd "$(dirname "$0")"
APP="build/HolidayOverlay.app"
if [[ ! -d "$APP" || "${1:-}" == "--rebuild" ]]; then ./build.sh; fi
# Restart if it's already running.
pkill -x HolidayOverlay 2>/dev/null && sleep 0.5 || true
open "$APP"
echo "Holiday Overlay is running. Look for the snowflake in the menu bar; ⌃⌥⌘C toggles it."
