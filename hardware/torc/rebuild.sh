#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)"
test "$(git rev-parse HEAD)" = a5205cb184f0d52147569feb986a5a5554421ab6 || {
  echo "Run inside a disposable vcad checkout at the revision in README.md" >&2
  exit 1
}
test -z "$(git status --porcelain)" || { echo "Expected a clean checkout" >&2; exit 1; }
mkdir -p crates/vcad-ecad-{pcb,symbols}/examples
cp "$bundle"/source/{torc.rs,torc_a1.rs,torc_migrate.rs,torc_power.loon,torc_probe.rs,torc_review.rs,torc_bridge.rs} crates/vcad-ecad-pcb/examples/
cp "$bundle/source/torc_kicad.rs" crates/vcad-ecad-symbols/examples/
export CARGO_PROFILE_DEV_DEBUG=0
cargo build -p vcad-loon --example loon2vcad
cargo build -p vcad-ecad-pcb -p vcad-ecad-symbols --example torc --example torc_a1 --example torc_review --example torc_kicad --example torc_bridge
out="$(mktemp -d)"
echo "Rebuild: $out"
e="$(cargo metadata --no-deps --format-version 1 | jq -r .target_directory)/debug/examples"
mkdir "$out/A2"
for d in A02 A1; do
  if [[ "$d" == A02 ]]; then exe=torc; base=torc-a02; else exe=torc_a1; base=torc-a1; fi
  mkdir "$out/$d"
  cp -R "$bundle/$d/Muni.pretty" "$bundle/$d/fp-lib-table" "$bundle/$d/torc.loon" "$out/$d/"
  export VCAD_KICAD_FOOTPRINTS="$out/$d" TORC_DFM="$out/A2/dfm.json"
  "$e/loon2vcad" "$out/$d/torc.loon" | "$e/$exe" > "$out/$d/$base.vcad"
  "$e/torc_kicad" "$out/$d/$base.kicad_pcb" < "$out/$d/$base.vcad"
done
(cd "$out"; "$e/torc_review" < A1/torc-a1.vcad | tee A2/review.log)
cp -R "$out/A1/Muni.pretty" "$out/A1/fp-lib-table" "$out/A2/"
TORC_DFM="$out/A2/bridge-dfm.json" "$e/torc_bridge" < "$out/A1/torc-a1.vcad" > "$out/A2/torc-a2.vcad"
"$e/torc_kicad" "$out/A2/torc-a2.kicad_pcb" < "$out/A2/torc-a2.vcad"
for f in pins.csv bom.csv dfm.json bridge-dfm.json; do cmp "$out/A2/$f" "$bundle/A2/$f"; done
(cd "$out"; shasum -a 256 -c "$bundle/boards.sha256")
if command -v kicad-cli >/dev/null; then
  for path in A02/torc-a02 A1/torc-a1 A2/torc-a2; do
    (cd "$out/${path%/*}"
      kicad-cli pcb drc --exit-code-violations --schematic-parity --all-track-errors -o drc.rpt "${path##*/}.kicad_pcb"
      kicad-cli sch erc -o erc.rpt "${path##*/}.kicad_sch"
      grep -Eq 'Errors 0 +Warnings 1' erc.rpt && grep -q 'Open collector and Tri-state' erc.rpt || exit 1)
  done
else
  echo "KiCad CLI not installed: external DRC, parity and ERC not run." >&2
fi
cargo test -p vcad-ecad-pcb -p vcad-ecad-symbols --lib
cargo test -p vcad-loon --test pcb_cutouts
