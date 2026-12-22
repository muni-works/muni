/**
 * 3D / renders — the palette in linear RGB (renderers are linear: entering
 * sRGB 0.416 as linear reads as yellow). Generated from the sRGB tokens.
 */
import { flame, themes, neon } from "../foundation";
import { body } from "./industrial";
import { board } from "./pcb";

export const toLinear = (hex: string): [number, number, number] => {
  const n = parseInt(hex.slice(1, 7), 16);
  const f = (c: number) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255].map((c) => +f(c / 255).toFixed(4)) as [number, number, number];
};

export const renderPalette = {
  flame: flame.dark,
  "body-black": body.black.hex,
  "body-white": body.white.hex,
  mask: board.mask.hex,
  silk: board.silk.standard.hex,
  enig: board.copperArt.hex,
  "bg-paper": themes.light.bg,
  "bg-dark": themes.dark.bg,
  ...Object.fromEntries(Object.entries(neon).map(([k, v]) => [`neon-${k}`, v])),
} as const;

export const render = {
  background: { light: themes.light.bg, dark: themes.dark.bg },
  emissive: { pilot: { colour: flame.dark, strength: 4.0, note: "light pipe at full; breath scales 1.0 → 0.4" } },
  lighting: "neutral studio rig (irys-light): warm key upper-left, cool fill, rim behind. No coloured lights.",
  camera: { hero: "3/4 iso, 30° elevation, FOV 30", detail: "orthographic or FOV 20" },
} as const;
