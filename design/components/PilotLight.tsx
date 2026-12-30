import type { HTMLAttributes } from "react";

/**
 * PilotLight — the small dot that says "this is on".
 *
 * Needs dist/pilot-light.css (tokens, keyframes, reduced-motion opt-out).
 * See design/PILOT-LIGHT.md for when to use which state.
 *
 *   <PilotLight state="on" label="Live" />
 */

export type PilotState = "off" | "idle" | "warm" | "on" | "alert";

interface PilotLightProps extends HTMLAttributes<HTMLSpanElement> {
  state?: PilotState;
  size?: "sm" | "md" | "lg";
  /** Burn without breathing (e.g. many lights on one screen). */
  still?: boolean;
  /** Accessible name. Without one the dot is decorative (aria-hidden). */
  label?: string;
}

export function PilotLight({
  state = "idle",
  size = "sm",
  still = false,
  label,
  className = "",
  ...props
}: PilotLightProps) {
  return (
    <span
      className={`pilot-light ${className}`.trim()}
      data-state={state}
      data-size={size === "sm" ? undefined : size}
      data-static={still || undefined}
      role={label ? "img" : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
      {...props}
    />
  );
}
