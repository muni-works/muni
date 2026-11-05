#!/bin/sh
# Move a stream's finished footage off the Mac to the store (mew by default).
#
#   stream/offload.sh 2026-11-05_2000   # one session
#   stream/offload.sh                   # every session still on the Mac
#
# A session is ~/Movies/muni-lab/<name>/ (kino's events.jsonl, chapters.txt)
# plus the OBS recordings made while it ran (program, screen, close-up),
# which OBS and Source Record write loose into ~/Movies/muni-lab. A loose
# file belongs to the latest session that started before it. Files still
# open (OBS still recording) are left for the next run. rsync deletes each
# file from the Mac only once its copy is complete.
set -e
STORE="${STORE:-mew:/mnt/data/cam/muni-lab}"
LOCAL="${LOCAL:-$HOME/Movies/muni-lab}"
host="${STORE%%:*}"
root="${STORE#*:}"

# The session a loose recording belongs to: the latest .start older than it.
owner() {
  best=""
  for s in "$LOCAL"/*/.start; do
    [ -f "$s" ] || continue
    [ "$1" -nt "$s" ] || continue
    if [ -z "$best" ] || [ "$s" -nt "$best" ]; then best="$s"; fi
  done
  [ -n "$best" ] && basename "$(dirname "$best")"
}

move() {  # move <file> <session name>
  rsync -t --partial --remove-source-files -- "$1" "$host:$root/$2/"
}

offload() {  # offload <session name>
  name="$1"
  dir="$LOCAL/$name"
  [ -f "$dir/.start" ] || { echo "no session $name in $LOCAL" >&2; return 1; }
  ssh "$host" "mkdir -p '$root/$name'"
  left=0
  for f in "$LOCAL"/*.mov "$LOCAL"/*.mkv "$LOCAL"/*.mp4; do
    [ -f "$f" ] || continue
    [ "$(owner "$f")" = "$name" ] || continue
    if lsof -t "$f" >/dev/null 2>&1; then
      echo "still recording, left for later: $(basename "$f")" >&2
      left=1
      continue
    fi
    move "$f" "$name"
  done
  # kino's log and chapters.
  for f in "$dir"/*; do
    [ -f "$f" ] && move "$f" "$name"
  done
  if [ "$left" = 0 ]; then
    rm -f "$dir/.start"
    rmdir "$dir" 2>/dev/null || true
  fi
  echo "offloaded $name → $STORE/$name" >&2
}

if [ -n "$1" ]; then
  offload "$1"
else
  for s in "$LOCAL"/*/.start; do
    [ -f "$s" ] && offload "$(basename "$(dirname "$s")")"
  done
fi
