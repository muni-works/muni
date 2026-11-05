#!/bin/sh
# One camera's Frigate recording as a single 720p file starting at an exact
# time, for `kino recut`. Run on the Frigate host (mew).
#
#   stream/frigate-clip.sh garage "2026-11-04 17:02:42" 600 garage.mp4
#
# The time is UTC (Frigate's folders are UTC). Frigate keeps ~10 s segments
# at recordings/<date>/<hour>/<camera>/<MM.SS>.mp4.
set -e
cam="$1"; start="$2"; secs="$3"; out="$4"
[ -n "$out" ] || { echo "usage: $0 <camera> '<YYYY-MM-DD HH:MM:SS utc>' <seconds> <out.mp4>" >&2; exit 1; }
root="${FRIGATE_RECORDINGS:-/mnt/data/frigate/recordings}"
t0=$(date -u -d "$start" +%s)
list=$(mktemp)
first=""
# Every segment that starts from 20 s before the window to its end.
for d in $(seq $(( (t0 - 20) / 3600 * 3600 )) 3600 $(( t0 + secs ))); do
  dir="$root/$(date -u -d "@$d" +%Y-%m-%d/%H)/$cam"
  [ -d "$dir" ] || continue
  for f in "$dir"/*.mp4; do
    mmss=$(basename "$f" .mp4)
    m=${mmss%.*}; x=${mmss#*.}
    s=$(( $d + (1$m - 100) * 60 + (1$x - 100) ))  # 1MM-100: no octal on leading zeros
    [ "$s" -ge $(( t0 - 20 )) ] && [ "$s" -lt $(( t0 + secs )) ] || continue
    [ -n "$first" ] || first=$s
    echo "file '$f'" >> "$list"
  done
done
[ -n "$first" ] || { echo "no $cam footage at $start" >&2; exit 1; }
# Join the segments as-is first: each starts at t=0, and decoding the concat
# straight into filters froze on the first frame.
joined=$(mktemp --suffix=.mp4)
ffmpeg -loglevel error -y -f concat -safe 0 -i "$list" -c copy "$joined"
ffmpeg -loglevel error -y -ss $(( t0 - first )) -t "$secs" -i "$joined" \
  -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2" \
  -c:v libx264 -preset ultrafast -crf 22 -c:a aac -b:a 96k "$out"
rm -f "$list" "$joined"
echo "$out: $cam from $start, ${secs}s" >&2
