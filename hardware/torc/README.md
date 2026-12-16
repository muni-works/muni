# muni / torc Si · A2 bridge study

**HOLD · Do not fabricate, populate or power.** Start with the [A2.0 bridge change and placement comparison](A2/bridge.md), then the [A1 electrical audit and release blockers](A2/review.md). The 60 mm Si controller explores a nominal 48 V bus, two 2+2 power/CAN connectors, direct USB and a centered rear encoder. It is not the Ethernet firmware target.

A2.0 changes only the bypass return copper relative to A1. KiCad CLI 9.0.8 reports [zero board violations, opens or parity errors](A2/drc.rpt) and [one unresolved SPI warning](A2/erc.rpt). The board has 690 segments and 150 through vias. All three local capacitors now retain both connections in the 0.70 mm width screen. The inherited silk still identifies the A1 base. **The driver move and Kelvin redesign are proposals, not routed changes.**

| Check | A0.2 | A1 |
|---|---:|---:|
| Electrical references / connected nets | 58 / 53 | 63 / 55 |
| Trace segments / through vias | 673 / 139 | 685 / 144 |
| Native DRC issues / split nets | 0 / 0 | 0 / 0 |
| KiCad 9.0.3 board violations / opens / parity mismatches | 0 / 0 / 0 | 0 / 0 / 0 |
| KiCad ERC errors / warnings | 0 / 1 | 0 / 1 |
| GHB routed length, no barrels | 33.60 mm | 23.75 mm |
| Generic four-layer manufacturing screen | not the release candidate | 0 error rules, 1 warning rule |

**A0.2** preserves the legacy trial pad winding. It is a regression fixture, not a fallback build. Starting with the 0.55 mm A0.1 via floor, the opt-in cleanup removed three contained traces and 13 single-layer vias. Three exposed escape tails were separately tested and deleted by coordinate. Generated library tables, linked schematic pins, unconnected-pad names and moved references permit a real project-level parity check. See A02/route.log, drc.rpt and erc.rpt.

**A1** corrects the top-view winding of the provisional IC and transistor patterns by reflecting the circuit and local pad coordinates together. The four-hole perimeter is symmetric. USB is now at the bottom in KiCad, phases at the top. A separate LOGO1 footprint uses the Muni SVG artwork, independent of J7. The phase, polarity, revision and NO FAB strokes remain with J7; moving it moves that legend. The FR4 preview is dark; black mask and orange ink are cosmetic requests, not ordered finishes. The silkscreen layer itself specifies no ink color.

**A2/** contains the shared BOM and pad inventory, baseline dfm.json and A2.0 bridge-dfm.json. The rebuild also writes a separate native-only A1 pour experiment. Neither A1 nor A2.0 includes that alternate fill.

## Reproduction

Use Bash, Rust, jq, shasum and a disposable clean [vcad checkout](https://github.com/muni-works/vcad/pull/1295). KiCad CLI 9 is optional for the external checks. The script copies examples into that checkout and Cargo can update its lockfile. Run from this directory:

~~~sh
here=$PWD
work=$(mktemp -d)
git clone --depth 1 --filter=blob:none --no-checkout https://github.com/muni-works/vcad.git "$work/vcad"
cd "$work/vcad"
git sparse-checkout set crates fuzz lib mecheval/graders shared third_party
git fetch --depth 1 origin a5205cb184f0d52147569feb986a5a5554421ab6
git checkout --detach FETCH_HEAD
bash "$here/rebuild.sh"
~~~

Look for the printed Rebuild directory. It contains the A02, A1 and A2 native documents, linked KiCad projects, local libraries and reports. The source tree tracks their inputs and 12 board/project hashes rather than generated CAD. A2/torc-a2.vcad and A2/torc-a2.kicad_pro are the new study. They are produced from the checked A1 document by [torc_bridge.rs](source/torc_bridge.rs).

The editable inputs are each revision's torc.loon and Muni.pretty, plus the Rust finish passes. The migration tool reconstructs the A1 starting layout from A0.2 and source/torc_power.loon; it is not needed to edit A1. Run it on a scratch copy only. torc_probe.rs records the coarse pad-row search and gate-route candidates, not a mechanical fit test. torc_review.rs runs from a directory with A2/ and takes the A1 native document on stdin. Its connectivity matrix tests the intended wiring, not a vendor CAD database.

For the external checks, from a copy of A1 with both project library tables:

~~~sh
kicad-cli pcb drc --schematic-parity --all-track-errors -o drc.rpt torc-a1.kicad_pcb
kicad-cli sch erc -o erc.rpt torc-a1.kicad_sch
~~~

No exclusions were added. Review ERC even when the process exits successfully. The linked schematic uses generated symbols and named nets; the power-source typing models harness input at J4, USB input at J6 and the bus-fed diode cathode D3.2 as an OR5 source. It does not simulate branch behavior. KiCad adds 28 unconnected-pad names, not 28 functional nets. The vcad KiCad reader loses the four interior rings on reimport. The exporter verifies all Edge.Cuts coordinates directly, including every cutout. Retain the native source as master.

## vcad development

The pinned vcad revision adds circular Loon cutouts, edge checks, KiCad via-size preflight, a contact-layer detector, opt-in redundant-copper pruning and annulus-to-assigned-pad checks. A former D1 position left 0.073 mm beside an LED via against 0.150 mm required. This is not a comprehensive via-to-via or unassigned-pad audit. Cleanup skips zones, arcs and net ties, requires an approval predicate for vias and retests connectivity and DRC. It cannot infer thermal intent. Keep intentional via arrays protected. The A1 drill adjustments are board-specific.

No production plots, orders or machine instructions are included.
