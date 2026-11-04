#!/bin/sh
# Go live: serve the overlay and run kino against OBS. Cuts and graphics run
# themselves: the branch you're on is "Now", commits pop notes, garage motion
# and screen changes pick the shot.
#
#   GARAGE_URI=rtsp://... stream/live.sh            # watches this repo
#   GARAGE_URI=rtsp://... stream/live.sh ~/Developer/rose ...
#
# OBS must be open with the muni lab collection (see README). kino reads the
# OBS websocket password from OBS's own config.
set -e
: "${GARAGE_URI:?set GARAGE_URI to the room camera RTSP url (low-res substream if it has one)}"
GARAGE_URI_SUB="${GARAGE_URI_SUB:-$GARAGE_URI}"
# The mic you talk into (ffmpeg avfoundation index): talking cuts to the close-up.
MIC="${MIC:-0}"
# The "Now" title. Empty follows the checked-out branch instead.
TASK="${TASK-Ascending the Kardashev scale}"
here="$(cd "$(dirname "$0")" && pwd)"
kino_dir="${KINO_DIR:-$HOME/Developer/kino}"
repos="${*:-$(git -C "$here" rev-parse --show-toplevel)}"

cd "$kino_dir"
cargo build -q --release -p kino
target="$(cargo metadata -q --format-version 1 --no-deps | sed 's/.*"target_directory":"\([^"]*\)".*/\1/')"
kino="$target/release/kino"

python3 -m http.server 8765 -d "$here" >/dev/null 2>&1 &
trap 'kill $! 2>/dev/null' EXIT

# Inputs: what you're working on (git), where you are (garage motion),
# whether the screen is worth showing (screen novelty, read through OBS), and
# whether you're talking (voice activity on the mic, framed by the close-up).
"$kino" live --obs --overlay 127.0.0.1:8766 \
  "$kino worker git ${TASK:+--task '$TASK'} $repos" \
  "$kino worker room --uri $GARAGE_URI_SUB --feed cam-wide" \
  "$kino worker screen --source screen --feed screen-main" \
  "$kino worker speaker --uri avfoundation::$MIC --target host --feed cam-close --quality 0.95"
