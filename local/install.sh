#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
home="$HOME/.ollama-serving"
label=com.kripu77.ollama
plist="$HOME/Library/LaunchAgents/$label.plist"

mkdir -p "$home" "$HOME/.ollama/logs"
rsync -a --delete --exclude /ollama /Applications/Ollama.app/Contents/Resources/ "$home/"
(cd "$repo" && go build -o "$home/ollama" .)

cat >"$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>$home/ollama</string><string>serve</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
  <key>EnvironmentVariables</key><dict><key>OLLAMA_KEEP_ALIVE</key><string>2h</string></dict>
  <key>StandardOutPath</key><string>$HOME/.ollama/logs/serving.log</string>
  <key>StandardErrorPath</key><string>$HOME/.ollama/logs/serving.log</string>
</dict>
</plist>
PLIST
plutil -lint "$plist" >/dev/null

launchctl disable "gui/$UID/com.ollama.ollama"
pkill -f /Applications/Ollama.app || true
launchctl bootout "gui/$UID/$label" 2>/dev/null || true
until ! lsof -nP -iTCP:11434 -sTCP:LISTEN >/dev/null; do sleep 1; done
launchctl bootstrap "gui/$UID" "$plist"
until curl -sf localhost:11434/api/version >/dev/null; do sleep 1; done
echo "serving $(git -C "$repo" rev-parse --short HEAD) from $home"
