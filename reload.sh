#!/bin/bash
# Copies the page again (after you edit web/index.html) and reloads the clock.
set -euo pipefail
cd "$(dirname "$0")"
cp web/index.html "$HOME/Library/Application Support/DuoClock/web/index.html"
launchctl kickstart -k "gui/$(id -u)/com.duoclock.agent"
echo "Reloaded."
