#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rustc --edition 2021 -O replay.rs -o "$tmp/replay"
jq -r '.R as $r | .profiles[] | [$r,.mur,.mm,.L,(.terms[][])] | @tsv' annulus-fine.json | "$tmp/replay"
