import type { PilotState } from "./PilotLight";

type Status = "complete" | "active" | "pending" | "error" | "offline";

interface StatusIndicatorProps {
  status: Status;
  label?: string;
  size?: "sm" | "md";
}

const statusStyles: Record<Status, string> = {
  complete: "bg-green-500",
  // OPEN (D-PL4): whether "in progress" pulses, breathes or holds still.
  active: "bg-primary animate-pulse motion-reduce:animate-none",
  pending: "bg-fg-muted",
  error: "bg-danger", // steady: faults never pulse
  offline: "border border-fg-muted bg-transparent",
};

/**
 * StatusIndicator is the square, task-status dot (complete/active/…).
 * PilotLight is the round "this is on" dot. Where a status means "live",
 * it maps onto a pilot light state; `complete` has no pilot equivalent
 * (done is not alive). See design/PILOT-LIGHT.md, decision D-PL4.
 */
export const statusToPilot: Record<Status, PilotState | null> = {
  complete: null,
  active: "on",
  pending: "idle",
  error: "alert",
  offline: "off",
};

export function StatusIndicator({
  status,
  label,
  size = "md",
}: StatusIndicatorProps) {
  const dotSize = size === "sm" ? "w-1.5 h-1.5" : "w-2 h-2";

  return (
    <div className="inline-flex items-center gap-2">
      <span className={`${dotSize} ${statusStyles[status]}`} />
      {label && (
        <span className={`text-sm ${status === "error" ? "text-danger" : ""}`.trim()}>{label}</span>
      )}
    </div>
  );
}
