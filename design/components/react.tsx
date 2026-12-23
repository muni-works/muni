/**
 * React wrappers, only where React has to own the state. Everything else is
 * a class name: <button className="r-btn">. Needs rhym.css, not rhym().
 */
import { useEffect, useId, useRef, useState, type ButtonHTMLAttributes, type DetailedHTMLProps, type HTMLAttributes, type ReactNode } from "react";
import type { RhymScale } from "./scale";
import type { RhymLimb } from "./limb/element";

// The two elements work in JSX as they are: <rhym-scale label="wrist" min={-100} max={110} value={v} onInput={…} />
type El<T, P> = DetailedHTMLProps<HTMLAttributes<T>, T> & P;
interface ScaleAttributes { label?: string; unit?: string; min?: number; max?: number; from?: number; to?: number; value?: number; at?: number; home?: number; step?: number; marks?: number; disabled?: boolean; lost?: boolean }
interface LimbAttributes { state?: "ready" | "moving" | "stopped" | "failed"; disabled?: boolean; at?: number[]; to?: number[]; active?: number | null }
declare module "react" {
  namespace JSX { interface IntrinsicElements { "rhym-scale": El<RhymScale, ScaleAttributes>; "rhym-limb": El<RhymLimb, LimbAttributes> } }
}

interface ArmButtonProps extends Omit<ButtonHTMLAttributes<HTMLButtonElement>, "onClick"> {
  /** What the button says once armed. Name the consequence: "Delete 3 recordings". */
  arm: string;
  onConfirm: () => void;
}

/** Two presses for anything that can't be undone. Lets go after four seconds. */
export function ArmButton({ arm, onConfirm, children, className = "", onBlur, ...props }: ArmButtonProps) {
  const [armed, setArmed] = useState(false);
  useEffect(() => {
    if (!armed) return;
    const t = setTimeout(() => setArmed(false), 4000);
    return () => clearTimeout(t);
  }, [armed]);
  return (
    <button
      type="button"
      {...props}
      className={`r-btn ${className}`.trim()}
      data-armed={armed ? "" : undefined}
      onBlur={(e) => { setArmed(false); onBlur?.(e); }}
      onClick={() => { if (armed) onConfirm(); setArmed(!armed); }}
    >
      {armed ? arm : children}
    </button>
  );
}

interface ToggleProps { on: boolean; onChange: (on: boolean) => void; children: ReactNode; disabled?: boolean }

export function Toggle({ on, onChange, children, disabled }: ToggleProps) {
  return <button type="button" className="r-toggle" aria-pressed={on} disabled={disabled} onClick={() => onChange(!on)}>{children}</button>;
}

interface ChipsProps<T extends string> { label: string; options: readonly T[]; value: T; onChange: (value: T) => void }

/** One of a few. Native radios, so the arrow keys work. */
export function Chips<T extends string>({ label, options, value, onChange }: ChipsProps<T>) {
  const name = useId();
  return (
    <div className="r-chips" role="radiogroup" aria-label={label}>
      {options.map((o) => <label key={o}><input type="radio" name={name} checked={o === value} onChange={() => onChange(o)} />{o}</label>)}
    </div>
  );
}

interface DialogProps { open: boolean; onClose: () => void; title: string; children: ReactNode; actions?: ReactNode }

export function Dialog({ open, onClose, title, children, actions }: DialogProps) {
  const ref = useRef<HTMLDialogElement>(null);
  const id = useId();
  useEffect(() => {
    const d = ref.current;
    if (!d || d.open === open) return;
    if (open) d.showModal(); else d.close();
  }, [open]);
  return (
    <dialog ref={ref} className="r-dialog" aria-labelledby={id} onClose={onClose}>
      <h2 id={id}>{title}</h2>
      {children}
      {actions && <footer>{actions}</footer>}
    </dialog>
  );
}
