/**
 * PCB — mask, silk, finish and silk typography for every Muni board.
 * Sources: badj FAB_README.md, limb-controller set_finish.py, torc A23–A25,
 * electronics/STANDARD.md (deleted; recovered from rose 67474a4). See media/pcb.md.
 */
import { FLAME } from "../foundation";

const silkFlame = FLAME.toUpperCase();

export const board = {
  mask: { name: "matte black", kicad: "Black", hex: "#121316" },
  finish: "ENIG",
  // Silk: white is the family standard and every fab can make it. Orange
  // (the flame) is a per-board request, confirmed with the CM (decision P1).
  silk: {
    standard: { name: "white", kicad: "White", hex: "#FFFFFF" },
    flame: { name: "muni orange", kicad: `${silkFlame}FF`, hex: silkFlame },
  },
  // Copper as art: the logo and phase letters as bare ENIG through mask openings.
  copperArt: { name: "bare ENIG", hex: "#D9A84C" },
} as const;

export const silkType = {
  font: "KiCad stroke (or vcad stroke font drawn as lines). No TrueType.",
  minCapHeightMm: 0.7,
  lineWidth: (heightMm: number) => Math.max(0.15, +(heightMm * 0.15).toFixed(3)),
  minLineMm: 0.15,
  clearanceToCopperMm: 0.35,
  sizesMm: { title: 1.65, label: 1.0, legend: 0.8, fine: 0.7 },
  case: "UPPER for the title block and connector labels; values in their own case (0x3C, 4L · 1.6mm)",
} as const;

// The title block every board carries, in this order.
export const titleBlock = [
  "MUNI · <BOARD>",
  "REV <letter><n>   e.g. REV A2",
  "CODE <first 7 hex of the Loon master's SHA-256>",
  "<layers>L · <thickness>MM · ENIG / BLK",
] as const;

export const logoFootprints = ["muni_logo_8mm", "muni_logo_12mm", "muni_logo_16mm", "muni_logo_20mm"] as const;
