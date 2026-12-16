# torc Si A2.0 | Bridge current paths

**Hold for redesign.** The routed change is limited to C20, C21 and C22 returns. The driver placement, sensing topology, provisional land patterns, 1 oz four-layer assumption and supply protection are still A1. The 48 V, 20 A continuous and 60 A peak figures are design questions, not ratings.

## What the original test missed

A1 checked the two connectors, bulk capacitors, MOSFETs, phase lugs and shunts after filtering out thin traces. It never checked the three 100 nF local DC-link capacitors. All three negative terminals shared 34.31 mm of 0.15 mm F.Cu copper in total. This is a network length, not the length of an individual current loop.

The high-frequency path of interest runs from the local capacitor positive pad through the high-side device, switch node, low-side device and shunt to the capacitor negative pad. This describes the commutation loop, not a command to turn on both devices. A2.0 keeps the positive-side escapes and replaces the shared return with three short 1.00 mm front escapes, 0.75 mm via connections, two 0.70/0.35 mm through vias each and 1.60 mm In1 branches into the common shunt return trunk.

| Leg | Local cap | High / low | Shunt | Via pair center, mm | In1 branch end, mm |
|---|---|---|---|---|---|
| A / U | C20 | Q1 / Q2 | R20 | 43.85, 12.55 | 40.35, 24.35 |
| B / V | C21 | Q3 / Q4 | R21 | 33.85, 12.55 | 30.20, 24.35 |
| C / W | C22 | Q5 / Q6 | R22 | 24.22, 12.45 | 19.60, 23.75 |

The pairs are 1 mm apart along X. These branches still share copper at the trunk. They are neither isolated grounds nor Kelvin sense traces. The test checks topological continuity, not barrel capacity, current division, loop area, impedance, overshoot or temperature.

| Test | A1 | A2.0 |
|---|---:|---:|
| Both local cap terminals reach their leg with all copper | 3/3 | 3/3 |
| Both still reach it with traces below 0.70 mm omitted | 0/3 | 3/3 |
| Segments / vias | 685 / 144 | 690 / 150 |
| Native violations / split nets | 0 / 0 | 0 / 0 |
| Via-in-pad sites on generic profile | 12 | 12 |

The [Rust pass](../source/torc_bridge.rs) checks positive to high drain and negative to shunt return. As a negative control it deletes one new via pair at a time in memory. Only the corresponding capacitor must fail, even allowing thin traces. All three controls passed. The [DFM screen](bridge-dfm.json) still requires a decision on via-in-pad. [KiCad DRC](drc.rpt) is clean; [ERC](erc.rpt) still warns on U2.27 SDO and U3.7 MISO. No waiver applied.

## Next placement, not routed

Start with U2 at **(24.25, 28.50) mm** in the next placement pass. For each gate the survey adds the planar distance from GH or GL to Q.4 and from Q.3 back to SH or SP. The proxy uses pad centers, omits the internal gate path and does not check obstacles. It ranks candidate placements, not actual loop length or inductance. The comparison holds all other footprints and U2 orientation fixed. See [TI DRV8353, pin functions and §11.1](https://www.ti.com/lit/ds/symlink/drv8353.pdf).

| U2 center, mm | Largest span proxy | Six-span sum | Decision |
|---|---:|---:|---|
| 21.00, 30.85 | 50.08 mm | 207.50 mm | A1 and routed A2.0 |
| 24.25, 28.50 | 42.22 mm | 167.93 mm | First trial, re-place C2 to C6 and C32; check rear pad/via clearance |
| 36.75, 29.50 | 41.40 mm | 182.82 mm | Alternate, shifts penalty to C and occupies logo area |
| 30.00, 28.50 | 35.62 mm | 156.44 mm | Avoid stacking the driver over the encoder without field, noise and thermal evidence |

VM to C4.1 is 4.25 mm in XY, and VM to C32.1 is 15.41 mm across sides. Reserve local same-side space at VM for 100 nF and at least 10 µF effective capacitance at the chosen bus ceiling. Separate VM bypass current from the VDRAIN sense route. Keep the charge pump and VGLS/DVDD loops with U2 when moving it. Do not substitute the remote bulk pair for driver bypassing.

## Power-stage schematic changes to review

| Phase | High drive / return | Low drive / source reference | Proposed independent current pickoffs |
|---|---|---|---|
| A | U2.6 / 7 to Q1 gate / source | U2.8 / 9 to Q2 gate / R20 high | U2.9 / 10 to R20 sense + / − |
| B | U2.15 / 14 to Q3 gate / source | U2.13 / 12 to Q4 gate / R21 high | U2.12 / 11 to R21 sense + / − |
| C | U2.16 / 17 to Q5 gate / source | U2.18 / 19 to Q6 gate / R22 high | U2.19 / 20 to R22 sense + / − |

Replace the trial two-land shunts with qualified Kelvin patterns. Keep each SN off the general ground pour until its own return pickoff. SP is also the low-side driver reference, so place each positive pickoff at the source-side terminal immediately beside the low FET. Do not add a series filter impedance to SP without reviewing the gate return. Use separate sense nets and explicit terminal ties, or four-terminal symbols and lands, so a general GND connection cannot satisfy the check. Route GH with SH and GL with SP, not along a phase lug. Reserve individual gate damping positions near Q.4; choose values only after slew, Miller and fault review.

At 1 mΩ, just 0.10 mΩ of common-path resistance creates a 10% error. At 60 A, that is 6 mV input error and 120 mV at gain 20. With a nominal 3.3 V reference, the ideal ±60 A output range at gain 20 is 0.45 to 2.85 V. Check offset, gain tolerance, common-mode bounce, output swing, sample timing and fault thresholds before accepting that range. A gain change does not remove shared-path error.

## Release gates

- **Current and cooling:** A constant two-switch path at 3.5 mΩ each plus one 1 mΩ shunt costs 3.2 W at 20 A or 28.8 W at 60 A, excluding copper and switching. This is a stress example, not a three-phase RMS model. Define peak duration, duty, hot resistance, SOA, shunt pulse rating, copper stack and heat extraction. Replace the merged drain trial with a reviewed [Infineon land pattern](https://www.infineon.com/assets/row/public/documents/24/49/infineon-bsc035n10ns5-datasheet-en.pdf).
- **Input and braking:** Specify the 18650 series count, charged voltage, BMS disconnect behavior and chain load. Budget inrush and fuse coordination, reverse polarity, a defined regenerative energy sink and independent hardware shutdown. D4 is DNP. The nominal 94 µF alone rises from 48 to 60 V after only 0.061 J of added energy. This is not an allowable transient limit.
- **Verification:** Obtain reviewed footprints, a real stackup, current/thermal and parasitic analysis, then repeat DRC, ERC, via and cutout checks. The [full audit](review.md) covers the remaining logic, connector, USB and cost gates. No build or powered evaluation is authorized.
