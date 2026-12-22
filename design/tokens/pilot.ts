/**
 * Muni Design System — Pilot Light Tokens
 *
 * Pilot Light is muon's design treatment (muon docs/design.md, 2026-10-07):
 * one orange flame in a dark, warm, quiet room. On muni.works the flame is a
 * small dot: cold when off, warming on hover, burning (and breathing) on the
 * page you are in. Whether the flame may mean "current / on" here, which muon
 * forbids, is decision D-PL2 in design/PILOT-LIGHT.md.
 *
 * Values are lifted verbatim from the muni.works nav (web/src/styles/chrome.css)
 * so that adopting the tokens is a visual no-op. See design/PILOT-LIGHT.md.
 *
 * The flame is sRGB #ff6600 written as hex (with 8-digit alpha) on purpose:
 * that is what every live surface uses today. Its OKLCH equivalent is
 * oklch(0.696 0.204 43.49), which is NOT palette.orange[500] (see D-PL1).
 */

// The flame and its alpha steps. Alpha suffixes are hex bytes (aa ≈ 67 %).
export const flame = {
  DEFAULT: "#ff6600", // burning: the active dot
  warm: "#ff6600aa", // warming: hover fill (67 %)
  "glow-strong": "#ff6600aa", // outer glow at full breath (67 %)
  "glow-soft": "#ff660066", // outer glow at low breath, hover glow (40 %)
  "ring-strong": "#ff660026", // inner ring at full breath (15 %)
  "ring-soft": "#ff660014", // inner ring at low breath (8 %)
} as const;

// Non-flame states.
export const pilotColor = {
  on: flame.DEFAULT,
  warm: flame.warm,
  // Cold: stone-500 at 35 %. Hue 58.071 is the Tailwind stone hue the site uses.
  idle: "oklch(0.553 0.013 58.071 / 35%)",
  // Alert: muon's dark-theme fault red. Proposed, not yet on any site.
  // Steady by rule: muon faults "never fade, pulse or auto-dismiss".
  alert: "#ff5a4a",
  "alert-glow": "#ff5a4aaa",
  "alert-ring": "#ff5a4a26",
  off: "transparent",
  "off-border": "oklch(0.553 0.013 58.071 / 35%)",
} as const;

// Anatomy: dot → ring (tight 2 px halo, spread only) → glow (soft blur).
export const pilotSize = {
  sm: "6px", // nav, lists, inline status (the canonical size)
  md: "8px", // cards, status rows
  lg: "12px", // hero, hardware status panels
  ring: "2px", // ring spread, constant across sizes
} as const;

// Glows as complete box-shadow values. "high" and "low" are the two ends of a breath.
export const glow = {
  high: `0 0 0 ${pilotSize.ring} ${flame["ring-strong"]}, 0 0 10px 1px ${flame["glow-strong"]}`,
  low: `0 0 0 ${pilotSize.ring} ${flame["ring-soft"]}, 0 0 6px 0 ${flame["glow-soft"]}`,
  warm: `0 0 6px ${flame["glow-soft"]}`,
  alert: `0 0 0 ${pilotSize.ring} ${pilotColor["alert-ring"]}, 0 0 10px 1px ${pilotColor["alert-glow"]}`,
  none: "none",
} as const;

// Motion: one breath every 3.2 s (≈ 19 per minute, a resting human breath),
// ease-in-out, peaking at the ends and dimming at 50 %. Alert never breathes.
export const pilotMotion = {
  breath: "3.2s",
  "breath-ease": "ease-in-out",
  // State changes (idle → warm → on). Plain `ease`, matching chrome.css.
  change: "0.2s",
  "change-ease": "ease",
} as const;

// Keyframes for the breath. `from`/`to` are implicit: the element's own
// box-shadow (glow.high), so only the low point is declared.
export const pilotKeyframes = {
  "pilot-breathe": {
    "50%": { "box-shadow": "var(--pilot-glow-low)" },
  },
} as const;

export const pilot = {
  flame,
  color: pilotColor,
  size: pilotSize,
  glow,
  motion: pilotMotion,
  keyframes: pilotKeyframes,
} as const;
