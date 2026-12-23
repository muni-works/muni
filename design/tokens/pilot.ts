/**
 * rhym, the Muni design system — Pilot Light Tokens
 *
 * The idea is from muon's Pilot Light treatment (muon docs/design.md, 2026-10-07):
 * one orange flame in a dark, warm, quiet room. On muni.works the flame is a
 * small dot: cold when off, warming on hover, burning (and breathing) on the
 * page you are in. In Muni, orange means "here" or "alive" (SYSTEM.md S3).
 *
 * Geometry and timing come from the muni.works nav (web/src/styles/chrome.css).
 * Colors come from foundation.ts, per theme: nothing here is a literal, so a
 * change to FLAME reaches every glow. See design/PILOT-LIGHT.md.
 */
import { flame as flameByTheme, motion, themes } from "./foundation";

type PilotTheme = "dark" | "light" | "hc";

// Alpha suffixes as hex bytes, shared by the flame and the alert.
const alpha = {
  strong: "aa", // outer glow at full breath, hover fill (67 %)
  soft: "66", // outer glow at low breath, hover glow (40 %)
  ring: "26", // inner ring at full breath (15 %)
  "ring-soft": "14", // inner ring at low breath (8 %)
} as const;

// Anatomy: dot → ring (tight 2 px halo, spread only) → glow (soft blur).
export const pilotSize = {
  sm: "6px", // nav, lists, inline status (the canonical size)
  md: "8px", // cards, status rows
  lg: "12px", // hero, hardware status panels
  ring: "2px", // ring spread, constant across sizes
} as const;

const colorFor = (theme: PilotTheme) => ({
  flame: flameByTheme[theme], // burning: the active dot
  warm: flameByTheme[theme] + alpha.strong, // warming: hover fill
  // OPEN (D-PL8): the idle gray. `faint` (#6b5a44 on dark) is a suggestion, not a decision.
  // hc has no glow to tell them apart, so idle goes pale: its tan `faint` sits too near the flame.
  idle: theme === "hc" ? themes.hc.label : themes[theme].faint,
  // Steady by rule: faults never fade, pulse or auto-dismiss.
  alert: themes[theme].fault,
  "off-border": themes[theme].faint,
});

// Complete box-shadow values. "high" and "low" are the two ends of a breath.
// High contrast has no glow at all: the solid dot carries it.
const glowFor = (theme: PilotTheme) => {
  if (theme === "hc") return { high: "none", low: "none", warm: "none", alert: "none", none: "none" };
  const f = flameByTheme[theme];
  const a = themes[theme].fault;
  return {
    high: `0 0 0 ${pilotSize.ring} ${f}${alpha.ring}, 0 0 10px 1px ${f}${alpha.strong}`,
    low: `0 0 0 ${pilotSize.ring} ${f}${alpha["ring-soft"]}, 0 0 6px 0 ${f}${alpha.soft}`,
    warm: `0 0 6px ${f}${alpha.soft}`,
    alert: `0 0 0 ${pilotSize.ring} ${a}${alpha.ring}, 0 0 10px 1px ${a}${alpha.strong}`,
    none: "none",
  };
};

export const pilotColor = { dark: colorFor("dark"), light: colorFor("light"), hc: colorFor("hc") };
export const glow = { dark: glowFor("dark"), light: glowFor("light"), hc: glowFor("hc") };

// Motion: one breath every 3.2 s (≈ 19 per minute, a resting human breath),
// ease-in-out, peaking at the ends and dimming at 50 %. Alert never breathes.
export const pilotMotion = {
  breath: `${motion.breath.ms / 1000}s`,
  "breath-ease": motion.breath.ease,
  // State changes (idle → warm → on). Plain `ease`, matching chrome.css.
  change: "0.2s",
  "change-ease": "ease",
} as const;

// Keyframes for the breath. `from`/`to` are implicit: the element's own
// box-shadow (glow high), so only the low point is declared.
export const pilotKeyframes = {
  "pilot-breathe": {
    "50%": { "box-shadow": "var(--pilot-glow-low)" },
  },
} as const;

export const pilot = {
  color: pilotColor,
  size: pilotSize,
  glow,
  motion: pilotMotion,
  keyframes: pilotKeyframes,
} as const;
