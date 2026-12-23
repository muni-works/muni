/**
 * Industrial design — color, material, finish (CMF) and the light language.
 * Sources: kywy arm DESIGN-LANGUAGE.md §3, V10.8.md, GRYP-LOOK.md (dir D),
 * kywy head/CMF.md, kywy README, BVR mcu-leds (archive). See media/industrial.md.
 */
import { FLAME, neon, themes } from "../foundation";

export const body = {
  black: { hex: "#121213", finish: "satin", note: "default colorway" },
  white: { hex: "#ECECE9", finish: "satin", note: "white colorway; metal stays black" },
} as const;

// One accent per product, at the working end: tool flange, grip pad, bill tip, ear panels.
export const accent = {
  flame: { hex: FLAME, note: "the product's one accent and its pilot light" },
  families: { make: neon.green, world: neon.cyan, body: neon.red, power: neon.yellow, mind: neon.orange, silicon: "#4d4d4f" },
} as const;

export const cmf = [
  { part: "shells, sleeves", material: "PA12", process: "MJF, dyed, vapor-smoothed", color: "body", finish: "satin" },
  { part: "shells (MVP / 1k)", material: "PETG → PC/ABS", process: "FDM → injection, MT-11010 texture", color: "body", finish: "satin" },
  { part: "structural metal", material: "6061 / 5052 aluminum", process: "machined, Type II anodize", color: "black", finish: "satin" },
  { part: "accent ring / inlay", material: "SLA resin or fluorescent masterbatch", process: "printed or molded, bonded flush", color: "flame", finish: "satin" },
  { part: "grip faces", material: "TPU", process: "printed or cast", color: "flame", finish: "matte" },
  { part: "gears, racks", material: "POM", process: "machined / molded", color: "black", finish: "as-molded" },
  { part: "light pipes", material: "PC / PMMA", process: "molded", color: "clear, frosted", finish: "frosted" },
  { part: "screens, windows", material: "glass", process: "dead-front black", color: "black", finish: "gloss (the only gloss)" },
  { part: "fasteners", material: "steel", process: "black oxide", color: "black", finish: "hidden from visible faces" },
] as const;

// What a light means on every machine. Breath = the pilot light curve (3.2 s, ease-in-out).
export const lights = [
  { state: "off", color: "none", pattern: "dark" },
  { state: "standby (alive, ready)", color: `flame ${FLAME}`, pattern: "breath 3.2 s", note: "the pilot light: lit while the machine sleeps" },
  { state: "operating", color: `flame ${FLAME}`, pattern: "steady" },
  { state: "needs attention", color: `warn yellow ${themes.dark.warn}`, pattern: "steady" },
  { state: "fault", color: `fault red ${themes.dark.fault}`, pattern: "steady", note: "never breathes; shown with a word on any screen" },
  { state: "e-stop", color: "red", pattern: "steady", note: "red mushroom on yellow (ISO 13850)" },
  { state: "camera / mic live", color: "white", pattern: "steady", note: "hardware-wired, cannot be overridden" },
] as const;

export const rules = [
  "two body tones: black #121213 or white #ECECE9, satin",
  "one accent per product, at the working end",
  "metal is black anodized; no bare chrome, no gloss except glass",
  "no brown, no gradients, no decorative perforation or stripes",
  "fasteners hidden from visible faces",
  "at most one small logo, never on the accent",
] as const;
