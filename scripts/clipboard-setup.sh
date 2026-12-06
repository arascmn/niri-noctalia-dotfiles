#!/usr/bin/env bash
# Clipboard manager setup for cliphist
# Run once at startup

# Start cliphist store daemons if not running
if ! pgrep -f "wl-paste --type text --watch cliphist store" >/dev/null; then
    wl-paste --type text --watch cliphist store &
fi

if ! pgrep -f "wl-paste --type image --watch cliphist store" >/dev/null; then
    wl-paste --type image --watch cliphist store &
fi

echo "Clipboard manager started"