/**
 * <rhym-scale>: a value you can grab. A joint, a speed, a grip, a height.
 *
 *   <rhym-scale label="shoulder" min="-60" max="110" from="-180" to="180" unit="°" value="20"></rhym-scale>
 *
 * Attributes
 *   label, unit   what it is, and what it counts
 *   min, max      how far it goes
 *   from, to      what the scale draws; give a group the same pair and their zeros line up
 *   value         where you want it
 *   at            where it really is, when that lags behind (a machine). Defaults to value
 *   home          where it catches. Defaults to 0 when 0 is in range, else min
 *   step          one arrow key (1). Shift gives a tenth of it
 *   digits        after the point. Defaults to enough for that tenth
 *   marks         a longer mark every so many
 *   disabled      looks, but can't be moved
 *   lost          no signal: says so instead of a number
 *
 * Events, all bubbling
 *   input         the value is changing under the hand
 *   change        it was let go, typed or stepped
 *   rhym:jog      detail 1 or -1 while a nudge arrow is held, 0 on release. A machine
 *                 calls preventDefault() and moves itself; otherwise the value steps
 *   rhym:wake     detail true when pointed at or focused, false after
 *
 * Keys: left and right step, Page Up and Down take ten, type a number and press Enter.
 * Inside data-r="scales", up and down walk the group; elsewhere they step too.
 */
import { clamp, feel, marks, snap, unfeel, type Range } from "./feel";

const SVG = "http://www.w3.org/2000/svg";
const minus = (s: string) => s.replace("-", "−");
const el = <K extends keyof HTMLElementTagNameMap>(tag: K, cls: string, text = "") => Object.assign(document.createElement(tag), { className: cls, textContent: text });

// So the module can be imported where there is no page (a server render).
const Base = (typeof HTMLElement === "undefined" ? class {} : HTMLElement) as typeof HTMLElement;

export class RhymScale extends Base {
  static observedAttributes = ["label", "unit", "min", "max", "from", "to", "value", "at", "home", "step", "digits", "marks", "disabled", "lost"];

  /** True while a hand is on it. */
  held = false;
  #entry = "";
  #timer = 0;
  #hover = false;
  #ready = false;
  #parts!: { name: HTMLElement; v: HTMLElement; unit: HTMLElement; svg: SVGSVGElement; fill: SVGPathElement; goal: SVGPathElement; ends: HTMLElement[]; nudges: HTMLElement[]; box: HTMLElement };

  #n(name: string, or: number) { const s = this.getAttribute(name), v = s === null || s === "" ? NaN : Number(s); return Number.isFinite(v) ? v : or; }
  get min() { return this.#n("min", 0); }
  get max() { return this.#n("max", 100); }
  get step() { return this.#n("step", 1); }
  get range(): Range { const { min, max } = this; return { min, max, home: this.#n("home", min <= 0 && max >= 0 ? 0 : min) }; }
  get value() { return clamp(this.#n("value", this.range.home), this.range); }
  set value(v: number) { this.setAttribute("value", String(v)); }
  get at() { return this.#n("at", this.value); }
  set at(v: number) { this.setAttribute("at", String(v)); }
  get disabled() { return this.hasAttribute("disabled"); }
  set disabled(v: boolean) { this.toggleAttribute("disabled", v); }
  /** What has been typed and not yet entered. */
  get typing() { return this.#entry !== ""; }
  get #from() { return this.#n("from", this.min); }
  get #span() { return this.#n("to", this.max) - this.#from; }
  get #digits() { return this.#n("digits", String(this.step / 10).split(".")[1]?.length ?? 0); }
  /** What Shift moves by: never finer than the number can show. */
  get #tenth() { return Math.max(this.step / 10, 10 ** -this.#digits); }
  /** A number the way this scale writes it. */
  format(v: number) { const s = Math.abs(v).toFixed(this.#digits); return (v < 0 && Number(s) !== 0 ? "−" : "") + s; }

  connectedCallback() {
    if (!this.#ready) { this.#ready = true; this.#build(); this.#listen(); }
    this.#scale(); this.#draw();
  }
  disconnectedCallback() { this.#jog(0); }
  attributeChangedCallback(name: string) {
    if (!this.#ready) return;
    if (name !== "value" && name !== "at") this.#scale();
    if (name === "disabled" || name === "lost") { if (this.#blocked) { this.#entry = ""; this.#jog(0); } }
    this.#draw();
  }
  get #blocked() { return this.disabled || this.hasAttribute("lost"); }

  #build() {
    const name = el("span", "r-s-name"), box = el("span", "r-s-scale"), num = el("span", "r-s-num"), v = el("span", "r-s-v"), unit = el("i", "");
    const svg = document.createElementNS(SVG, "svg"); svg.setAttribute("preserveAspectRatio", "none"); svg.setAttribute("aria-hidden", "true");
    for (const c of ["fine", "mid", "home", "ends", "rail", "fill", "goal"]) { const p = document.createElementNS(SVG, "path"); p.setAttribute("class", `r-s-${c}`); svg.append(p); }
    const ends = [el("small", ""), el("small", "")];
    const nudges = [-1, 1].map((d) => { const s = el("span", "r-s-nudge", d < 0 ? "‹" : "›"); s.dataset.d = String(d); s.setAttribute("aria-hidden", "true"); return s; });
    box.append(svg, ...ends, ...nudges); num.append(v, unit); this.replaceChildren(name, box, num);
    this.#parts = { name, v, unit, svg, box, ends, nudges, fill: svg.querySelector(".r-s-fill")!, goal: svg.querySelector(".r-s-goal")! };
    this.setAttribute("role", "slider");
    if (!this.hasAttribute("tabindex")) this.tabIndex = 0;
  }

  /** The parts that only change when the range does. */
  #scale() {
    const { name, unit, svg, ends, nudges } = this.#parts, r = this.range, from = this.#from, span = this.#span;
    const label = this.getAttribute("label") ?? "", u = this.getAttribute("unit") ?? "", fine = marks(span), mid = this.#n("marks", fine * 5);
    const x = (v: number) => `${((v - from) / span) * 100}%`, k = 360 / span, p = (v: number) => ((v - from) * k).toFixed(2);
    const run = (step: number, h: number) => { let d = ""; for (let i = Math.ceil(r.min / step - 1e-9); i * step <= r.max + 1e-9; i++) d += `M${p(i * step)} ${14 - h}V14`; return d; };
    const set = (c: string, d: string) => svg.querySelector(`.r-s-${c}`)!.setAttribute("d", d);
    svg.setAttribute("viewBox", "0 0 360 26");
    set("fine", run(fine, 4)); set("mid", run(mid, 7)); set("home", `M${p(r.home)} 0V14`); set("ends", `M${p(r.min)} 5V14M${p(r.max)} 5V14`); set("rail", `M${p(r.min)} 14H${p(r.max)}`);
    name.textContent = label; unit.textContent = u; unit.toggleAttribute("data-word", /[a-z]/i.test(u));
    [r.min, r.max].forEach((v, i) => { ends[i].textContent = minus(String(v)); ends[i].style.left = nudges[i].style.left = x(v); });
    this.setAttribute("aria-label", label); this.setAttribute("aria-valuemin", String(r.min)); this.setAttribute("aria-valuemax", String(r.max)); this.setAttribute("aria-disabled", String(this.#blocked));
  }

  #draw() {
    const { v, fill, goal } = this.#parts, r = this.range, k = 360 / this.#span, lost = this.hasAttribute("lost"), to = this.value, at = this.at;
    const p = (n: number) => ((n - this.#from) * k).toFixed(2), stiff = this.#span / 72;
    fill.setAttribute("d", `M${p(r.home)} 14H${p(at)}`); goal.setAttribute("d", `M${p(to)} 2V20`);
    const text = lost ? "lost" : this.#entry ? minus(this.#entry) : this.format(at);
    if (v.textContent !== text) v.textContent = text;
    this.toggleAttribute("data-typing", this.typing);
    this.toggleAttribute("data-near", (r.max > r.home && to > r.max - stiff) || (r.min < r.home && to < r.min + stiff));
    this.setAttribute("aria-valuenow", String(to)); this.setAttribute("aria-valuetext", lost ? "no signal" : `${this.format(to)} ${this.getAttribute("unit") ?? ""}`.trim());
  }

  #say(name: string, detail?: unknown, cancelable = false) { return this.dispatchEvent(detail === undefined ? new Event(name, { bubbles: true }) : new CustomEvent(name, { bubbles: true, cancelable, detail })); }
  #set(v: number, done: boolean) { const next = clamp(v, this.range), moved = next !== this.value; this.value = next; if (moved || done) this.#say("input"); if (done) this.#say("change"); }

  /** Light it up, as when its part of the machine is pointed at. */
  wake(on: boolean) { if (this.hasAttribute("data-active") === on) return; this.toggleAttribute("data-active", on); this.#say("rhym:wake", on); }
  #rest() { this.wake(this.held || this.#way !== 0 || this.#hover || document.activeElement === this); }

  // Holding an arrow. The page can move the machine itself; if not, the value steps.
  #way = 0;
  #jog(d: number) {
    if (this.#way === d) return;
    this.#way = d; clearInterval(this.#timer); this.#timer = 0;
    this.#parts?.nudges.forEach((n) => n.toggleAttribute("data-held", Number(n.dataset.d) === d));
    const mine = this.#say("rhym:jog", d, true);
    if (!mine) return;
    if (d) { const go = () => this.#set(snap(this.value + d * this.step, this.step), false); go(); this.#timer = window.setInterval(go, 60); } else this.#say("change");
  }

  #listen() {
    this.addEventListener("focus", () => this.#rest());
    this.addEventListener("blur", () => { this.cancel(); this.#rest(); });
    this.addEventListener("pointerenter", (e) => { if (e.pointerType === "mouse" && !e.buttons) { this.#hover = true; this.#rest(); } });
    this.addEventListener("pointerleave", () => { this.#hover = false; this.#rest(); });
    this.addEventListener("pointerdown", (e) => {
      if (e.button || this.#blocked) return;
      const nudge = (e.target as Element).closest<HTMLElement>(".r-s-nudge");
      if (nudge) {
        e.preventDefault(); this.#jog(Number(nudge.dataset.d));
        // Letting go, sliding off, losing the window: all of them stop it.
        const stop = () => { this.#jog(0); this.#rest(); for (const n of ["pointerup", "pointercancel", "blur"]) removeEventListener(n, stop); nudge.removeEventListener("pointerleave", stop); };
        for (const n of ["pointerup", "pointercancel", "blur"]) addEventListener(n, stop); nudge.addEventListener("pointerleave", stop);
        return;
      }
      const span = this.#span, per = span / this.#parts.box.getBoundingClientRect().width, r = this.range;
      let x = e.clientX, raw = unfeel(this.value, r, span), fine = this.value, moved = false;
      this.setPointerCapture(e.pointerId); this.cancel();
      const move = (m: PointerEvent) => {
        const d = (m.clientX - x) * per; x = m.clientX;
        if (!d || this.#blocked) return;
        moved = this.held = true; this.setAttribute("data-held", ""); this.wake(true);
        if (m.shiftKey) { fine = clamp(fine + d * 0.1, r); raw = unfeel(fine, r, span); this.#set(snap(fine, this.#tenth), false); }
        else { raw += d; fine = feel(raw, r, span); this.#set(snap(fine, this.step), false); }
      };
      this.addEventListener("pointermove", move);
      this.addEventListener("lostpointercapture", () => { this.removeEventListener("pointermove", move); this.removeAttribute("data-held"); this.held = false; if (moved) this.#say("change"); else this.focus(); this.#rest(); }, { once: true });
    });
    this.addEventListener("keydown", (e) => {
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      const group = this.closest<HTMLElement>('[data-r~="scales"]'), up = e.key === "ArrowUp" ? 1 : e.key === "ArrowDown" ? -1 : 0;
      if (up && group) { e.preventDefault(); const all = [...group.querySelectorAll<HTMLElement>("rhym-scale")]; all[all.indexOf(this) - up]?.focus(); return; }
      if (this.#blocked) return;
      const d = up || { ArrowLeft: -1, ArrowRight: 1, PageDown: -10, PageUp: 10 }[e.key];
      const done = () => e.preventDefault();
      if (d) { done(); this.#entry = ""; const by = e.shiftKey ? this.#tenth : this.step; this.#set(snap(this.value + d * by, this.#tenth), true); }
      else if (e.key === "Home" || e.key === "End") { done(); this.#entry = ""; this.#set(e.key === "Home" ? this.min : this.max, true); }
      else if (/^[\d.]$/.test(e.key) || (e.key === "-" && !this.#entry)) { done(); if (this.#entry.length < 6) this.#entry += e.key; this.#draw(); }
      else if (e.key === "Backspace" && this.typing) { done(); this.#entry = this.#entry.slice(0, -1); this.#draw(); }
      else if (e.key === "Enter" && this.typing) { done(); const v = Number(this.#entry); this.#entry = ""; if (Number.isFinite(v)) this.#set(snap(v, 10 ** -this.#digits), true); this.#draw(); }
      else if (e.key === "Escape" && this.typing) { done(); this.cancel(); }
    });
  }
  /** Drop whatever was typed. */
  cancel() { if (this.typing) { this.#entry = ""; this.#draw(); } }
}

if (typeof customElements !== "undefined" && !customElements.get("rhym-scale")) customElements.define("rhym-scale", RhymScale);
declare global { interface HTMLElementTagNameMap { "rhym-scale": RhymScale } }
