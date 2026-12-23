/**
 * rhym, the Muni design system — Foundations
 *
 * The medium-agnostic core every output is built from: web CSS, Typst print,
 * KiCad/PCB, terminal, GUI, CMF, video, sound. Rules live in design/SYSTEM.md;
 * this file holds the values.
 *
 * Source: muon's Pilot Light treatment (muon design/agency/treatment/tokens.toml,
 * adopted 2026-10-07 in d5a2993), with Muni overrides marked [muni].
 * Roles, not colors: consumers read role names, never raw hex.
 */

// ── The flame ────────────────────────────────────────────────────────────────
// One orange, written once. Every other orange in tokens/, build/ and dist/ is
// computed from this line, so changing it changes every medium. Run
// `npm run build && npm run check` afterwards: check fails if a shade loses contrast.
// Two things cannot follow by themselves: the print references below, and the
// logo SVGs in assets/logos (static files).
export const FLAME = "#ff6600";

const mix = (hex: string, to: 0 | 255, amount: number) =>
  "#" +
  [1, 3, 5]
    .map((i) => parseInt(hex.slice(i, i + 2), 16))
    .map((c) => Math.round(c + (to - c) * amount).toString(16).padStart(2, "0"))
    .join("");

// Every shade of a flame. A function so the design site can try other colors.
export const shades = (hex: string) => ({
  dark: hex, // on warm black: 7.15:1 against black ink
  light: mix(hex, 0, 0.167), // #d45500 on paper: 3.6:1 as a shape (WCAG 1.4.11)
  hc: mix(hex, 255, 0.12),
  press: { dark: mix(hex, 0, 0.12), light: mix(hex, 0, 0.278), hc: hex },
  // Orange as text exists only as the caret of the focused input.
  caret: { dark: mix(hex, 255, 0.2), light: mix(hex, 0, 0.396), hc: mix(hex, 255, 0.3) },
});

export const flame = {
  ...shades(FLAME),
  ink: "#000000", // what sits on the flame
  // Physical references for non-screen media (approximate; proof before use).
  // Set by hand: re-match these if FLAME changes.
  print: { cmyk: "0 70 100 0", pantone: "Pantone 1505 C (nearest; proof)" },
} as const;

// ── Themes ───────────────────────────────────────────────────────────────────
// Ratios are WCAG 2.x against bg; checked by `npm run check`.
export const themes = {
  dark: {
    bg: "#0b0907", // warm black
    surface: "#15110d", // overlays, raised panels
    raised: "#1e1813", // pressed rows, inputs
    hover: "#2a2119", // a pressable surface under the pointer
    press: "#4a3a2a", // and held down
    line: "#2a2119", // hairlines (non-text)
    "line-hi": "#4a3a2a", // box outlines (non-text)
    edge: "#8c7d69", // the outline of anything you can press or type in (≥ 3:1)
    text: "#e8e1d2",
    label: "#a08d70", // dim labels, still AA
    faint: "#6b5a44", // disabled glyphs, and the idle light
    sel: flame.dark,
    "sel-press": flame.press.dark,
    "sel-ink": flame.ink,
    caret: flame.caret.dark,
    ok: "#4fd88a",
    warn: "#e9c84a", // yellow, pulled away from orange
    fault: "#ff5a4a",
    info: "#4cc8e0",
    scrim: "#0b0907d9",
  },
  light: {
    bg: "#f3eee4", // paper
    surface: "#fbf8f2",
    raised: "#e9e2d5",
    hover: "#ddd4c5", // a pressable surface under the pointer
    press: "#cdc1ae", // and held down
    line: "#d9cfbf",
    "line-hi": "#8a7a64",
    edge: "#857560",
    text: "#1a140e",
    label: "#655644",
    faint: "#8a7a64",
    sel: flame.light,
    "sel-press": flame.press.light,
    "sel-ink": flame.ink,
    caret: flame.caret.light,
    ok: "#1b7840",
    warn: "#7d5c00",
    fault: "#c42020",
    info: "#1d6a80",
    scrim: "#f3eee4e0",
  },
  hc: {
    bg: "#000000",
    surface: "#000000",
    raised: "#1a1a1a",
    hover: "#333333", // a pressable surface under the pointer
    press: "#4d4d4d", // and held down
    line: "#a0805e",
    "line-hi": "#e8e1d2",
    edge: "#e8e1d2",
    text: "#ffffff",
    label: "#ece5d8",
    faint: "#a0805e",
    sel: flame.hc,
    "sel-press": flame.press.hc,
    "sel-ink": flame.ink,
    caret: flame.caret.hc,
    ok: "#5cff9a",
    warn: "#ffe066",
    fault: "#ff7070",
    info: "#6be4ff",
    scrim: "#000000f0",
  },
} as const;

export type ThemeName = keyof typeof themes;
export type Role = keyof (typeof themes)["dark"];

// ── Families ─────────────────────────────────────────────────────────────────
// Product families have a neon each. Neon is identity (names, covers, hero art),
// never status: a family color on a readout would read as ok/warn/fault.
export const neon = {
  orange: FLAME, // there is one orange, neon or not
  yellow: "#ffd400",
  red: "#ff2052",
  cyan: "#00f0ff",
  green: "#39ff14",
  purple: "#b388ff",
} as const;

export const family = {
  make: { neon: neon.green, label: "make" },
  world: { neon: neon.cyan, label: "world" },
  body: { neon: neon.red, label: "body" },
  power: { neon: neon.yellow, label: "power" },
  mind: { neon: neon.orange, label: "mind" },
  silicon: { neon: themes.dark.label, label: "silicon" },
} as const;

// Product identity colors as the web landing and the papers use them.
export const product = {
  tang: neon.yellow,
  vcad: neon.red,
  phyz: neon.cyan,
  frog: neon.green,
  ribt: neon.purple,
} as const;

// ── Type ─────────────────────────────────────────────────────────────────────
// Plex Sans for words and on-screen numbers, Plex Mono for code, silk and print tables. Both OFL 1.1, so they ship in
// every medium (web, Typst, video, GUI, firmware bitmaps).
export const type = {
  sans: ["IBM Plex Sans", "Inter", "system-ui", "sans-serif"],
  mono: ["IBM Plex Mono", "JetBrains Mono", "ui-monospace", "monospace"],
  serif: ["IBM Plex Serif", "Georgia", "serif"], // titles of pages people read, and long-form text; never in apps, on machines or below 20px
  weights: { body: 400, value: 500, title: 600 },
  capsTracking: "0.12em", // tracked caps: structure only, mono 600
  // Screen sizes (px), muon desktop / tablet.
  screen: {
    desktop: { label: 11, body: 14, value: 15, title: 12, display: 64 },
    tablet: { label: 13, body: 17, value: 18, title: 14, display: 96 },
  },
  // Print sizes (pt), the research template ladder.
  print: { xs: 6.5, sm: 7.5, body: 9, md: 10.5, lg: 13, xl: 16, display: 44 },
} as const;

// ── Shape ────────────────────────────────────────────────────────────────────
export const shape = {
  radius: 0, // everywhere. One exception: the pilot light dot is round.
  hairline: { screen: "1px", print: "0.5pt", hc: "2px" },
  rule: { print: "2pt" }, // cover rule
  shadow: "none", // depth is surface steps, not shadows
  glow: "pilot light only", // see PILOT-LIGHT.md
} as const;

// ── Grid ─────────────────────────────────────────────────────────────────────
// Terminals and TUIs are measured in cells. App sizes are in media/gui.md.
export const cell = {
  desktop: { w: 9, h: 20 },
  "desktop-large": { w: 11, h: 24 },
  tablet: { w: 12, h: 24, row: 2 },
  phone: { w: 12, h: 24, row: 2 },
  tty: { w: 1, h: 1 },
} as const;

// ── Motion ───────────────────────────────────────────────────────────────────
export const motion = {
  ease: "cubic-bezier(0.2, 0, 0, 1)", // one curve
  ms: { select: 80, overlay: 140, toast: 140, column: 180, workspace: 220 },
  out: 0, // exits are instant
  overlaySlide: "4px",
  breath: { ms: 3200, ease: "ease-in-out" }, // the live pilot light, nothing else
  never: ["readout values", "text", "faults", "layout", "orange outside selection"],
} as const;

// ── Glyphs ───────────────────────────────────────────────────────────────────
// The shared glyph set (text, TUI, GUI, print, e-ink). No Nerd Font, no emoji.
export const glyphs = {
  box: "─│┌┐└┘├┤┬┴┼━",
  on: "■",
  off: "□",
  trust: { measured: "■", derived: "●", modeled: "◐", none: "○" },
  nav: "›‹↑↓↵",
  bars: "▁▂▃▄▅▆▇█",
  hazard: "▞",
  misc: "°·×−±",
} as const;

export const foundation = {
  flame,
  themes,
  neon,
  family,
  product,
  type,
  shape,
  cell,
  motion,
  glyphs,
} as const;
