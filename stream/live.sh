#!/bin/sh
# Go live: serve the overlay and run kino against OBS. Graphics fill themselves:
# the branch you're on is "Now", every commit pops a note.
#
#   GARAGE_URI=rtsp://... stream/live.sh            # watches this repo
#   stream/live.sh ~/Developer/rose ...  # watches these instead
#
# OBS must be open with the muni lab collection (see README).
set -e
: "${GARAGE_URI:?set GARAGE_URI to the room camera RTSP url (low-res substream if it has one)}"
GARAGE_URI_SUB="${GARAGE_URI_SUB:-$GARAGE_URI}"
here="$(cd "$(dirname "$0")" && pwd)"
kino="${KINO_DIR:-$HOME/Developer/kino}"
repos="${*:-$(git -C "$here" rev-parse --show-toplevel)}"

OBS_WS_PASSWORD="$(python3 -c 'import json,os; print(json.load(open(os.path.expanduser("~/Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json")))["server_password"])')"
export OBS_WS_PASSWORD

python3 -m http.server 8765 -d "$here" >/dev/null 2>&1 &
trap 'kill $! 2>/dev/null' EXIT

cd "$kino"
# Inputs: what you're working on (git), where you are (garage motion), and
# whether the screen is worth showing (screen novelty, read through OBS).
cargo run -q --release -p kino -- live --obs --overlay 127.0.0.1:8766 \
  "python3 workers/git_markers.py $repos" \
  "python3 workers/room_motion.py --uri $GARAGE_URI_SUB --feed cam-wide" \
  "python3 workers/screen_novelty.py --source screen --feed screen-main"
