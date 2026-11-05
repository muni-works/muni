#!/bin/sh
# Go live: serve the overlay and run kino against OBS. Cuts and graphics run
# themselves: the branch you're on is "Now", commits pop notes, garage motion
# and screen changes pick the shot.
#
#   GARAGE_URI=rtsp://... MIC=iphone stream/live.sh
#
# OBS must be open with the muni lab collection (see README). kino reads the
# OBS websocket password from OBS's own config.
set -e
: "${GARAGE_URI:?set GARAGE_URI to the room camera RTSP url (low-res substream if it has one)}"
GARAGE_URI_SUB="${GARAGE_URI_SUB:-$GARAGE_URI}"
# The mic you talk into, by any part of its name, e.g. MIC=iphone (device
# numbers shift when headsets connect).
# List them: ffmpeg -f avfoundation -list_devices true -i ""
: "${MIC:?set MIC to your microphone name (see ffmpeg -f avfoundation -list_devices true -i \"\")}"
# The robot's own camera (optional): its motion can cut to cam-robot.
ROBOT_URI="${ROBOT_URI:-}"
# The robot's fornix feed, host:port (optional, read-only): its state in the panel.
ROBOT_FORNIX="${ROBOT_FORNIX:-}"
ROBOT_ID="${ROBOT_ID:-k1}"
# The "Now" title. Empty follows the checked-out branch instead.
TASK="${TASK-Ascending the Kardashev scale}"
here="$(cd "$(dirname "$0")" && pwd)"
kino_dir="${KINO_DIR:-$HOME/Developer/kino}"
# Activity: every public repo in ORG that has a checkout under ~/Developer,
# all branches (so all worktrees). Private repos stay off a public stream.
# Pass repo paths to watch those instead.
ORG="${ORG:-muni-works}"
discover() {
  for name in $(gh repo list "$ORG" --visibility public --limit 200 --json name -q '.[].name'); do
    for d in "$HOME/Developer"/*/; do
      [ -d "$d.git" ] || continue  # main checkouts only; worktrees share their branches
      case "$(git -C "$d" remote get-url origin 2>/dev/null)" in
        *[:/]"$ORG/$name".git | *[:/]"$ORG/$name") echo "${d%/}"; break ;;
      esac
    done
  done
}
repos="${*:-$(discover | tr '\n' ' ')}"
echo "watching: $repos" >&2

cd "$kino_dir"
cargo build -q --release -p kino
target="$(cargo metadata -q --format-version 1 --no-deps | sed 's/.*"target_directory":"\([^"]*\)".*/\1/')"
kino="$target/release/kino"

# One folder per stream: kino's event log, untouched copies of the camera
# streams (no re-encode), and YouTube chapters written on the way out. OBS
# records the program itself (Settings: record when streaming) next to it.
SESSION_DIR="${SESSION_DIR:-$HOME/Movies/muni-lab/$(date +%Y-%m-%d_%H%M)}"
mkdir -p "$SESSION_DIR"
echo "recording to: $SESSION_DIR" >&2
pids=""
record() {  # record <name> <rtsp url>: retries, a new part each time the camera returns
  (
    part=1
    while :; do
      f="$SESSION_DIR/$1-$part.mkv"
      ffmpeg -nostdin -loglevel error -rtsp_transport tcp -i "$2" -c copy -f matroska "$f" 2>/dev/null
      if [ -s "$f" ]; then part=$((part + 1)); else rm -f "$f"; fi
      sleep 5
    done
  ) &
  pids="$pids $!"
}
record garage "$GARAGE_URI"
[ -n "$ROBOT_URI" ] && record robot "$ROBOT_URI"

python3 -m http.server 8765 -d "$here" >/dev/null 2>&1 &
pids="$pids $!"
finish() {
  for p in $pids; do pkill -P "$p" 2>/dev/null; kill "$p" 2>/dev/null; done
  "$kino" chapters "$SESSION_DIR/events.jsonl" > "$SESSION_DIR/chapters.txt" 2>/dev/null &&
    echo "chapters: $SESSION_DIR/chapters.txt" >&2
}
trap finish EXIT
trap 'exit 130' INT TERM

# Inputs: what you're working on (git), where you are (garage motion),
# whether the screen is worth showing (screen novelty, read through OBS), and
# whether you're talking (voice activity on the mic, framed by the close-up),
# and what's playing in Music.
# Pacing: no shot under 5 s, a speaker keeps the shot 8 s after stopping, and
# an 8 s establishing wide of the room every 4 minutes when nobody is talking.
"$kino" live --obs --overlay 127.0.0.1:8766 --log "$SESSION_DIR/events.jsonl" --min-shot 5 --speech-hold 8 --establish cam-wide:240 \
  "$kino worker git --branches ${TASK:+--task '$TASK'} $repos" \
  "$kino worker room --uri $GARAGE_URI_SUB --feed cam-wide" \
  "$kino worker screen --source screen --feed screen-main" \
  "$kino worker speaker --uri 'avfoundation::$MIC' --target host --feed cam-close --quality 0.95" \
  "$kino worker music" \
  ${ROBOT_FORNIX:+"$kino worker robot --addr $ROBOT_FORNIX --id $ROBOT_ID"} \
  ${ROBOT_URI:+"$kino worker room --uri $ROBOT_URI --feed cam-robot --no-cards --desk 0,0,0,0 --mask-top 0 --mask-bottom 0"}
