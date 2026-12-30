/**
 * <rhym-limb>: the arm, as something you can take hold of. Needs three.
 *
 *   import "design/components/limb/element";
 *   <rhym-limb state="ready"></rhym-limb>
 *
 * Attributes
 *   state     ready (the light breathes), moving, stopped, failed (red)
 *   disabled  can be looked around, but not grabbed
 * Properties
 *   at        six joint angles in degrees: where it is
 *   to        where it is going. Drawn as an outline until it arrives
 *   active    the joint whose range is drawn, or null
 *   path      poses to trace the fingers through, or null
 *   held      true while a hand is on it
 * Events, all bubbling
 *   rhym:aim   detail six angles: where the hand is asking it to go. It never moves by itself
 *   rhym:wake  detail the joint under the pointer, or null
 * Drag a part to turn that joint. Drag the fingers and the other joints work it out.
 * Drag empty space to look around, double-click it to come back.
 */
import { clamp, feel, snap, unfeel } from "../feel";
import { home, joints } from "./arm";
import { scene, type Grab } from "./scene";

const Base = (typeof HTMLElement === "undefined" ? class {} : HTMLElement) as typeof HTMLElement;
const color: Record<string, string> = { failed: "--rhym-fault", stopped: "--rhym-faint" };
const TURN = 360; // every joint is felt on the same circle

export class RhymLimb extends Base {
  static observedAttributes = ["state", "disabled"];
  held = false;
  #view: ReturnType<typeof scene> | null = null;
  #at = [...home]; #to = [...home]; #active: number | null = null;
  #frame = 0; #seen = true; #off = new AbortController(); #eye?: IntersectionObserver;

  get at() { return this.#at; } set at(q) { this.#at = [...q]; this.#show(); }
  get to() { return this.#to; } set to(q) { this.#to = [...q]; this.#show(); }
  get active() { return this.#active; } set active(i) { if (i === this.#active) return; this.#active = i; this.#show(); }
  /** Set both at once, for a frame loop. */
  pose(at: number[], to: number[]) { this.#at = [...at]; this.#to = [...to]; this.#show(); }
  /** Where the fingers would be, in mm. x and z lie on the table, y is up. */
  tip(q = this.#at) { const p = this.#view?.tip(q); return p ? { x: p.x, y: p.y, z: p.z } : null; }
  set path(poses: number[][] | null) {
    const v = this.#view; if (!v) return;
    const pts = []; let q = this.#at;
    for (const p of poses ?? []) { const n = Math.max(1, Math.ceil(Math.max(...p.map((a, k) => Math.abs(a - q[k]))) / 4)); for (let k = 0; k <= n; k++) pts.push(v.tip(q.map((a, m) => a + ((p[m] - a) * k) / n))); q = p; }
    v.trace(pts);
  }
  /** Look from the front again. */
  reset() { this.#view?.reset(); }

  connectedCallback() {
    try { this.#view = scene(this); } catch { this.dataset.flat = ""; return; }
    this.#off = new AbortController(); const { signal } = this.#off;
    const still = matchMedia("(prefers-reduced-motion: reduce)"), t0 = performance.now();
    this.#hands(signal); this.#lamp(); this.#show();
    const seen = new MutationObserver(() => this.#lamp()); seen.observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] }); signal.addEventListener("abort", () => seen.disconnect());
    matchMedia("(prefers-color-scheme: light)").addEventListener("change", () => this.#lamp(), { signal });
    this.#eye = new IntersectionObserver(([e]) => { this.#seen = e.isIntersecting; }); this.#eye.observe(this);
    const tick = (t: number) => {
      this.#frame = requestAnimationFrame(tick);
      if (!this.#seen || !this.#view) return;
      // Ready breathes at 3.2 s. Everything else holds steady.
      this.#view.breathe((this.getAttribute("state") ?? "ready") === "ready" && !still.matches ? 0.8 + 0.2 * Math.cos(((t - t0) / 3200) * 2 * Math.PI) : 1); this.#view.draw();
    };
    this.#frame = requestAnimationFrame(tick);
  }
  disconnectedCallback() { cancelAnimationFrame(this.#frame); this.#eye?.disconnect(); this.#off.abort(); this.#view?.dispose(); this.#view = null; }
  attributeChangedCallback() { this.#lamp(); }

  #show() { this.#view?.show(this.#at, this.#to, this.#active); }
  #lamp() { this.#view?.light(getComputedStyle(this).getPropertyValue(color[this.getAttribute("state") ?? ""] ?? "--rhym-sel").trim()); }
  #say(name: string, detail: unknown) { this.dispatchEvent(new CustomEvent(name, { bubbles: true, detail })); }
  #wake(i: number | null) { if (i !== this.#active) { this.active = i; this.#say("rhym:wake", i); } }

  #hands(signal: AbortSignal) {
    const v = this.#view!, c = v.canvas; let grab: Grab = null, down = false;
    const under = (e: PointerEvent) => (this.hasAttribute("disabled") ? null : v.pick(e.clientX, e.clientY));
    const hint = (g: Grab) => { c.style.cursor = g === null ? "" : "grab"; this.toggleAttribute("data-tip", g === "tip"); };
    c.addEventListener("pointermove", (e) => { if (down || e.pointerType !== "mouse") return; const g = under(e)?.grab ?? null; hint(g); this.#wake(typeof g === "number" ? g : null); }, { signal });
    c.addEventListener("pointerleave", () => { if (!down) { hint(null); this.#wake(null); } }, { signal });
    c.addEventListener("pointerdown", (e) => {
      if (e.button) return;
      const p = under(e); grab = p?.grab ?? null; down = true; c.setPointerCapture(e.pointerId); let x = e.clientX, y = e.clientY;
      if (document.activeElement instanceof HTMLElement) document.activeElement.blur();
      if (grab !== null) { c.style.cursor = "grabbing"; if (typeof grab === "number") this.#wake(grab); }
      const g = grab, i = typeof g === "number" ? g : -1, j = i < 0 ? null : { ...joints[i], home: 0 };
      let raw = j ? unfeel(this.#to[i], j, TURN) : 0;
      const tip = v.tip(this.#to), off = g === "tip" ? tip.clone().sub(v.onPlane(x, y, tip) ?? tip) : null;
      const move = (m: PointerEvent) => {
        const dx = m.clientX - x, dy = m.clientY - y; x = m.clientX; y = m.clientY; if (!dx && !dy) return;
        if (g === null) return v.orbit(dx, dy);
        if (this.hasAttribute("disabled")) return;
        this.held = true; let q = [...this.#to];
        if (j) { const d = v.turn(i, p!.at, dx, dy); raw += m.shiftKey ? d * 0.1 : d; q[i] = clamp(snap(feel(raw, j, TURN), m.shiftKey ? 0.1 : 1), j); }
        else { const w = v.onPlane(x, y, tip); if (!w) return; q = v.reach(w.add(off!), q).map((a) => snap(a, 0.1)); }
        this.to = q; this.#say("rhym:aim", q);
      };
      c.addEventListener("pointermove", move, { signal });
      c.addEventListener("lostpointercapture", () => { c.removeEventListener("pointermove", move); down = this.held = false; hint(null); this.#wake(null); }, { once: true, signal });
    }, { signal });
    c.addEventListener("dblclick", (e) => { if (!v.pick(e.clientX, e.clientY)) v.reset(); }, { signal });
  }
}

if (typeof customElements !== "undefined" && !customElements.get("rhym-limb")) customElements.define("rhym-limb", RhymLimb);
declare global { interface HTMLElementTagNameMap { "rhym-limb": RhymLimb } }
