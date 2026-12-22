/**
 * Text / TUI — the ANSI 16 (muon [ansi], Pilot Light).
 * Orange is deliberately NOT in the 16: no third-party program can paint it.
 * Selection is truecolor flame (see build/system.ts) with black ink, else SGR 7 reverse.
 */
import { themes } from "../foundation";

const { bg, fault, ok, warn, info, text, label, "line-hi": lineHi } = themes.dark;

export const ansi = [
  bg, // 0  black       bg
  fault, // 1  red         fault
  ok, // 2  green       ok
  warn, // 3  yellow      warn
  "#7f93d6", // 4  blue        foreign only (ls dirs etc); Muni never uses it
  "#b08ad8", // 5  magenta     code keywords only
  info, // 6  cyan        info
  text, // 7  white       text
  lineHi, // 8  br black    line-hi, box drawing
  "#ff7a6d", // 9  br red
  "#7ce6a6", // 10 br green
  "#f3d978", // 11 br yellow
  "#a2b1e6", // 12 br blue
  "#c9aee6", // 13 br magenta
  "#7fd9ea", // 14 br cyan
  label, // 15 br white    label (dim text that still passes AA)
] as const;

// What each role means in CLI output (Rust: owo-colors / crossterm / nu-ansi-term).
export const cliRoles = {
  ok: 2,
  warn: 3,
  fault: 1,
  info: 6,
  label: 15,
  rule: 8,
} as const;
