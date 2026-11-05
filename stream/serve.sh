#!/bin/sh
# Keep `kino serve` running: it serves the overlay and lets the kino dock
# start and stop the stream. Settings for live.sh: ~/.config/kino/live.env.
#
#   stream/serve.sh            # run in the foreground
#   stream/serve.sh install    # as a LaunchAgent, always on at login
#
# install copies kino to ~/Library/Application Support/kino/kino: macOS ties
# Screen Recording permission to that exact binary, and the privacy and
# screen workers capture the display through it (OBS screenshots leak). Allow
# "kino" when asked, or in System Settings → Privacy & Security → Screen
# Recording. Reinstalling (a new kino) may need allowing again.
#   stream/serve.sh uninstall
set -e
here="$(cd "$(dirname "$0")" && pwd)"
kino_dir="${KINO_DIR:-$HOME/Developer/kino}"
label="works.muni.kino-serve"
plist="$HOME/Library/LaunchAgents/$label.plist"

kino_bin() {
  target="$(cd "$kino_dir" && PATH="$HOME/.cargo/bin:$PATH" cargo build -q --release -p kino >&2 &&
    PATH="$HOME/.cargo/bin:$PATH" cargo metadata -q --format-version 1 --no-deps | sed 's/.*"target_directory":"\([^"]*\)".*/\1/')"
  echo "$target/release/kino"
}

case "$1" in
  install)
    stable="$HOME/Library/Application Support/kino"
    mkdir -p "$stable"
    cp -f "$(kino_bin)" "$stable/kino"
    codesign -f -s - --identifier works.muni.kino "$stable/kino"
    kino="$stable/kino"
    mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
    cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array>
    <string>$kino</string><string>serve</string>
    <string>--dir</string><string>$here</string>
    <string>--port</string><string>18765</string>
    <string>--run</string><string>$here/live.sh</string>
    <string>--env</string><string>$HOME/.config/kino/live.env</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/kino-serve.log</string>
</dict></plist>
EOF
    launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$plist"
    echo "installed: http://localhost:18765/kino.html (log: ~/Library/Logs/kino-serve.log)" >&2
    ;;
  uninstall)
    launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
    rm -f "$plist"
    echo "uninstalled" >&2
    ;;
  *)
    exec "$(kino_bin)" serve --dir "$here" --port 18765 --run "$here/live.sh" --env "$HOME/.config/kino/live.env"
    ;;
esac
