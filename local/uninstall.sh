#!/usr/bin/env bash
set -euo pipefail
label=com.kripu77.ollama
launchctl bootout "gui/$UID/$label" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$label.plist"
launchctl enable "gui/$UID/com.ollama.ollama"
open -a Ollama
