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
G4_URI="${G4_URI:-}"
# The robot's fornix feed, host:port (optional, read-only): its state in the panel.
ROBOT_FORNIX="${ROBOT_FORNIX:-}"
ROBOT_ID="${ROBOT_ID:-k1}"
# Privacy: words that must never appear on screen (names,
# places), one per line, kept on this Mac only. Emails, IPs, keys, phone
# numbers and addresses are caught without listing them.
# PRIVACY_OFF=1 runs without the privacy guard (the screen isn't checked).
PRIVACY_OFF="${PRIVACY_OFF:-}"
PRIVATE_WORDS_FILE="${PRIVATE_WORDS_FILE:-$HOME/.config/kino/private-words}"
private_words="$( [ -f "$PRIVATE_WORDS_FILE" ] && grep -v '^#' "$PRIVATE_WORDS_FILE" | sed '/^[[:space:]]*$/d' | paste -sd, - )"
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

# One session per stream, kept on the store (mew), not the Mac:
# - the cameras' RTSP streams are copied untouched by ffmpeg running on the
#   store itself (they're served from there, so no Mac disk or network);
# - OBS records program, screen and close-up on the Mac while streaming, and
#   kino writes its event log; offload.sh moves those to the store on exit.
STORE="${STORE:-mew:/mnt/data/cam/muni-lab}"
SESSION="${SESSION:-$(date +%Y-%m-%d_%H%M)}"
SESSION_DIR="$HOME/Movies/muni-lab/$SESSION"
mkdir -p "$SESSION_DIR"
touch "$SESSION_DIR/.start"
store_host="${STORE%%:*}"
store_dir="${STORE#*:}/$SESSION"
echo "session: $STORE/$SESSION" >&2

# record <name> <rtsp url>, on the store: retries, a new part each time the
# camera comes back. Stopped by matching the session folder in its command.
record() {
  ssh "$store_host" "mkdir -p '$store_dir' && nohup sh -c '
    part=1
    while :; do
      f=\"$store_dir/$1-\$part.mkv\"
      ffmpeg -nostdin -loglevel error -rtsp_transport tcp -i \"$2\" -c copy -f matroska \"\$f\"
      if [ -s \"\$f\" ]; then part=\$((part + 1)); else rm -f \"\$f\"; fi
      sleep 5
    done' >/dev/null 2>&1 &"
}
record garage "$GARAGE_URI"
[ -n "$ROBOT_URI" ] && record robot "$ROBOT_URI"
[ -n "$G4_URI" ] && record g4 "$G4_URI"

pids=""
# Started from the dock, `kino serve` already serves the overlay.
if [ -z "$KINO_SERVED" ]; then
  if lsof -tiTCP:18765 -sTCP:LISTEN >/dev/null 2>&1; then
    echo "port 18765 is taken (lsof -iTCP:18765); the overlay would load the wrong page" >&2
    exit 1
  fi
  python3 -m http.server 18765 -d "$here" >/dev/null 2>&1 &
  pids="$pids $!"
fi
finish() {
  # Leave the screen covered: without the privacy worker nothing vouches for it.
  [ -n "$PRIVACY_OFF" ] || "$kino" worker privacy --cover 2>/dev/null || true
  for p in $pids; do kill "$p" 2>/dev/null; done
  ssh "$store_host" "pkill -f '$store_dir'" 2>/dev/null || true
  "$kino" chapters "$SESSION_DIR/events.jsonl" > "$SESSION_DIR/chapters.txt" 2>/dev/null &&
    echo "chapters: $(cat "$SESSION_DIR/chapters.txt" | wc -l | tr -d ' ') lines" >&2
  STORE="$STORE" "$here/offload.sh" "$SESSION" ||
    echo "offload incomplete; run: stream/offload.sh $SESSION" >&2
}
trap finish EXIT
trap 'exit 130' INT TERM

# Inputs: what you're working on (git), where you are (garage motion),
# whether the screen is worth showing (screen novelty, read through OBS), and
# whether you're talking (voice activity on the mic, framed by the close-up),
# and what's playing in Music.
# Pacing: no shot under 5 s, a speaker keeps the shot 8 s after stopping, and
# an 8 s establishing wide of the room every 4 minutes when nobody is talking.
privacy_worker=""
[ -n "$PRIVACY_OFF" ] || privacy_worker="$kino worker privacy ${private_words:+--deny-words '$private_words'}"
"$kino" live --obs --overlay 127.0.0.1:8766 --control 127.0.0.1:8767 --log "$SESSION_DIR/events.jsonl" --min-shot 4 --max-shot 10 --limit cam-g4:6:30 --mode ${MODE:-rotate} --speech-hold 8 --establish cam-wide:240 \
  "$kino worker git --branches ${TASK:+--task '$TASK'} $repos" \
  "$kino worker room --uri $GARAGE_URI_SUB --feed cam-wide --desk-feed cam-close" \
  "$kino worker screen --source screen-raw --feed screen-main" \
  ${privacy_worker:+"$privacy_worker"} \
  "$kino worker speaker --uri 'avfoundation::$MIC' --target host --feed cam-close --quality 0.95" \
  "$kino worker music" \
  ${ROBOT_FORNIX:+"$kino worker robot --addr $ROBOT_FORNIX --id $ROBOT_ID"} \
  ${ROBOT_URI:+"$kino worker room --uri $ROBOT_URI --feed cam-robot --no-cards --desk 0,0,0,0 --mask-top 0 --mask-bottom 0"} \
  ${G4_URI:+"$kino worker room --uri $G4_URI --feed cam-g4 --no-cards --desk 0,0,0,0 --weight 0.5"}
