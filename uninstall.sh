#!/bin/bash
# Stops DuoClock and removes it. Your wallpaper folder is kept unless you pass --all.
set -uo pipefail
LABEL="com.duoclock.agent"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Applications/DuoClock.app"
if [ "${1:-}" = "--all" ]; then rm -rf "$HOME/Library/Application Support/DuoClock"; fi
echo "DuoClock removed."
