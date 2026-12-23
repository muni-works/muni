/**
 * rhym behaviors. Native HTML does most of the work (dialog, popover, details,
 * radio, range); this adds what the browser leaves out. No framework.
 *
 *   import { rhym, toast } from "design/components/rhym";
 *   rhym();                       // once per page; it covers later markup too
 *
 * Opt in per element with data-r:
 *   toggle   a button that flips aria-pressed
 *   one      a group of buttons, one pressed
 *   arm      a button that needs two presses; data-arm is the armed label
 *   rows     an r-list whose r-pick buttons are walked with the arrow keys
 *   tabs     a role="tablist" whose tabs name their panels in aria-controls
 *   menu     a popover of r-item buttons, opened by popovertarget
 *   palette  a popover with a filter input and a listbox of r-item buttons
 *   hold     fires "rhym:hold" with detail true and false, only while held
 *   strip    the "on this page" links, marked as you scroll
 *   sort     a table whose headings are buttons
 *   scales   a group of <rhym-scale>, walked with up and down
 *   stop     the Stop button. Escape presses it when nothing is open, armed or half typed
 * Changes are announced as a bubbling "rhym:change" event.
 */

import "./scale";

const ARM_MS = 4000;

const all = <T extends Element = HTMLElement>(root: ParentNode, sel: string) => [...root.querySelectorAll<T>(sel)];
const hit = (e: Event, sel: string) => (e.target instanceof Element ? e.target.closest<HTMLElement>(sel) : null);
const say = (el: Element, name: string, detail: unknown) => el.dispatchEvent(new CustomEvent(`rhym:${name}`, { bubbles: true, detail }));
const usable = (els: HTMLElement[]) => els.filter((el) => !el.matches(":disabled, [hidden]"));

// ── Two presses ──────────────────────────────────────────────────────────────
const armed = new Map<HTMLElement, { label: string; timer: number }>();
const labelOf = (el: HTMLElement) => el.querySelector<HTMLElement>("[data-label]") ?? el;

function disarm(el: HTMLElement) {
  const was = armed.get(el);
  if (!was) return;
  clearTimeout(was.timer);
  armed.delete(el);
  el.removeAttribute("data-armed");
  labelOf(el).textContent = was.label;
  say(el, "change", { armed: false });
}

function onArm(e: MouseEvent) {
  const el = hit(e, '[data-r~="arm"]');
  if (!el) return;
  if (armed.has(el)) return disarm(el); // the second press goes through
  // Stop the first press here, before any click handler hears it.
  e.preventDefault();
  e.stopImmediatePropagation();
  const target = labelOf(el);
  armed.set(el, { label: target.textContent ?? "", timer: window.setTimeout(() => disarm(el), ARM_MS) });
  el.setAttribute("data-armed", "");
  target.textContent = el.dataset.arm ?? "Press again";
  say(el, "change", { armed: true });
}

// ── Walking lists with the arrow keys ────────────────────────────────────────
const step = (key: string, i: number, n: number, back: string, on: string) =>
  key === on ? Math.min(n - 1, i + 1) : key === back ? Math.max(0, i - 1) : key === "Home" ? 0 : key === "End" ? n - 1 : -1;

function pickRow(list: HTMLElement, row: HTMLElement) {
  all(list, ".r-pick").forEach((r) => {
    r.setAttribute("aria-pressed", String(r === row));
    r.closest("li")?.toggleAttribute("data-on", r === row);
    r.tabIndex = r === row ? 0 : -1;
  });
  say(list, "change", { value: row.dataset.value ?? row.textContent?.trim(), row });
}

function pickTab(tab: HTMLElement) {
  const list = tab.closest('[role="tablist"]');
  if (!list) return;
  all(list, '[role="tab"]').forEach((t) => {
    const on = t === tab;
    t.setAttribute("aria-selected", String(on));
    t.tabIndex = on ? 0 : -1;
    const panel = document.getElementById(t.getAttribute("aria-controls") ?? "");
    if (panel) panel.hidden = !on;
  });
  say(list, "change", { value: tab.id });
}

function pickOne(group: HTMLElement, button: HTMLElement) {
  all(group, "button").forEach((b) => b.setAttribute("aria-pressed", String(b === button)));
  say(group, "change", { value: button.dataset.value ?? button.textContent?.trim() });
}

// ── Popovers ─────────────────────────────────────────────────────────────────
let opener: HTMLElement | null = null;

function place(pop: HTMLElement, by: HTMLElement) {
  const a = by.getBoundingClientRect();
  const p = pop.getBoundingClientRect();
  const below = a.bottom + 4 + p.height <= innerHeight - 8;
  // Line up with the button's left edge, or its right edge when there's no room.
  pop.style.left = `${Math.max(8, a.left + p.width <= innerWidth - 8 ? a.left : Math.min(a.right, innerWidth - 8) - p.width)}px`;
  pop.style.top = `${below || a.top < p.height + 12 ? Math.min(a.bottom + 4, Math.max(8, innerHeight - p.height - 8)) : a.top - p.height - 4}px`;
}

function onToggle(e: Event) {
  const pop = e.target;
  if (!(pop instanceof HTMLElement) || !pop.matches(".r-pop")) return;
  const open = (e as ToggleEvent).newState === "open";
  const by = opener?.getAttribute("popovertarget") === pop.id ? opener : document.querySelector<HTMLElement>(`[popovertarget="${pop.id}"]`);
  if (pop.matches('[data-r~="palette"]')) return; // placed by CSS
  by?.setAttribute("aria-expanded", String(open));
  if (!open) return;
  if (by) place(pop, by);
  pop.style.opacity = "";
}

// "toggle" arrives a moment late, and keys pressed in that moment would be lost.
// So before it opens, say what the browser should focus as it does.
function onBeforeToggle(e: Event) {
  const pop = e.target;
  if (!(pop instanceof HTMLElement) || (e as ToggleEvent).newState !== "open") return;
  // Unseen until onToggle has placed it. Not `visibility`, which would refuse focus.
  if (pop.matches('.r-pop:not([data-r~="palette"])')) pop.style.opacity = "0";
  const input = pop.matches('[data-r~="palette"]') ? pop.querySelector("input") : null;
  const first = input ?? (pop.matches('[data-r~="menu"]') ? usable(all(pop, ".r-item"))[0] : undefined);
  if (!first) return;
  all(pop, "[autofocus]").forEach((x) => (x.autofocus = false));
  first.autofocus = true;
  if (input) { input.value = ""; filter(pop); }
}

// ── Palette: a combobox, so focus stays in the input ─────────────────────────

const shown = (pal: HTMLElement) => usable(all(pal, ".r-item"));

function light(pal: HTMLElement, item?: HTMLElement) {
  all(pal, ".r-item").forEach((x) => { x.toggleAttribute("data-active", x === item); x.setAttribute("aria-selected", String(x === item)); });
  const input = pal.querySelector("input");
  if (item) { item.id ||= `r-opt-${Math.random().toString(36).slice(2, 8)}`; input?.setAttribute("aria-activedescendant", item.id); item.scrollIntoView({ block: "nearest" }); }
  else input?.removeAttribute("aria-activedescendant");
}

function filter(pal: HTMLElement) {
  const words = (pal.querySelector("input")?.value ?? "").toLowerCase().split(/\s+/).filter(Boolean);
  all(pal, ".r-item").forEach((x) => { const t = x.textContent!.toLowerCase(); x.hidden = !words.every((w) => t.includes(w)); });
  const left = shown(pal);
  light(pal, left[0]);
  const none = pal.querySelector<HTMLElement>("[data-none]");
  if (none) none.hidden = left.length > 0;
}

// ── Hold to move ─────────────────────────────────────────────────────────────
let held: HTMLElement | null = null;
function hold(el: HTMLElement | null) {
  if (held === el) return;
  const last = held;
  held = el;
  if (last) { last.removeAttribute("data-held"); say(last, "hold", false); }
  if (el) { el.setAttribute("data-held", ""); say(el, "hold", true); }
}

// ── Sorting ──────────────────────────────────────────────────────────────────
function sort(th: HTMLTableCellElement) {
  const table = th.closest("table")!;
  const down = th.getAttribute("aria-sort") === "ascending";
  all(table, "th").forEach((x) => x.removeAttribute("aria-sort"));
  th.setAttribute("aria-sort", down ? "descending" : "ascending");
  const value = (tr: HTMLTableRowElement) => { const c = tr.cells[th.cellIndex]; return c.dataset.value ?? c.textContent!.trim(); };
  const num = th.hasAttribute("data-num");
  const n = (s: string) => parseFloat(s.replace("−", "-").replace(/,/g, ""));
  const body = table.tBodies[0];
  body.append(...[...body.rows].sort((a, b) => (num ? n(value(a)) - n(value(b)) : value(a).localeCompare(value(b))) * (down ? -1 : 1)));
}

// ── On this page ─────────────────────────────────────────────────────────────
function strip(nav: HTMLElement) {
  const links = all<HTMLAnchorElement>(nav, "a");
  const track = links[0]?.parentElement;
  const secs = links.map((a) => document.getElementById(a.hash.slice(1)));
  if (!track) return;
  let on = -2;
  let queued = false;
  const mark = () => {
    queued = false;
    const line = nav.getBoundingClientRect().bottom + 60;
    const end = innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
    const i = end ? secs.length - 1 : secs.findLastIndex((s) => s !== null && s.getBoundingClientRect().top <= line);
    if (i === on) return;
    on = i;
    links.forEach((a, j) => (j === i ? a.setAttribute("aria-current", "true") : a.removeAttribute("aria-current")));
    const a = links[i];
    if (a) track.scrollLeft = a.offsetLeft - track.offsetLeft - (track.clientWidth - a.offsetWidth) / 2;
  };
  const queue = () => { if (!queued) { queued = true; requestAnimationFrame(mark); } };
  addEventListener("scroll", queue, { passive: true });
  addEventListener("resize", queue);
  mark();
}

// ── Toasts ───────────────────────────────────────────────────────────────────
/** Say one thing that already happened. Make the tray early with rhym(), so screen readers hear it. */
export function toast(text: string, ms = 3000) {
  const el = Object.assign(document.createElement("div"), { className: "r-toast", textContent: text });
  tray().append(el);
  setTimeout(() => el.remove(), ms);
}
function tray() {
  const found = document.querySelector<HTMLElement>(".r-tray");
  if (found) return found;
  const el = Object.assign(document.createElement("div"), { className: "r-tray" });
  el.setAttribute("role", "status");
  document.body.append(el);
  return el;
}

// ── Start ────────────────────────────────────────────────────────────────────
let started = false;

export function rhym() {
  if (started) return;
  started = true;
  tray();
  all(document, '[data-r~="strip"]').forEach(strip);

  document.addEventListener("click", onArm, true);
  document.addEventListener("focusout", (e) => { const el = hit(e, "[data-armed]"); if (el) disarm(el); });

  document.addEventListener("click", (e) => {
    const by = hit(e, "[popovertarget]");
    if (by) opener = by;
    const toggle = hit(e, '[data-r~="toggle"]');
    if (toggle) { const on = toggle.getAttribute("aria-pressed") !== "true"; toggle.setAttribute("aria-pressed", String(on)); say(toggle, "change", { value: on }); }
    const chip = hit(e, '[data-r~="one"] button');
    if (chip) pickOne(chip.closest<HTMLElement>('[data-r~="one"]')!, chip);
    const row = hit(e, '[data-r~="rows"] .r-pick');
    if (row) pickRow(row.closest<HTMLElement>('[data-r~="rows"]')!, row);
    const tab = hit(e, '[data-r~="tabs"] [role="tab"]');
    if (tab) pickTab(tab);
    const th = hit(e, '[data-r~="sort"] th > button');
    if (th) sort(th.parentElement as HTMLTableCellElement);
    const item = hit(e, ".r-pop .r-item");
    if (item) { const pop = item.closest<HTMLElement>(".r-pop")!; pop.hidePopover(); if (!pop.matches('[data-r~="palette"]')) opener?.focus(); }
    const open = hit(e, "[data-dialog]");
    if (open) (document.getElementById(open.dataset.dialog!) as HTMLDialogElement | null)?.showModal();
    const close = hit(e, "[data-close]");
    if (close) close.closest("dialog")?.close(close.dataset.close);
  });

  document.addEventListener("keydown", (e) => {
    const pal = hit(e, '[data-r~="palette"]');
    if (pal) {
      const list = shown(pal);
      const i = step(e.key, list.findIndex((x) => x.hasAttribute("data-active")), list.length, "ArrowUp", "ArrowDown");
      if (e.key.startsWith("Arrow") && i >= 0) { e.preventDefault(); light(pal, list[i]); }
      if (e.key === "Enter") { e.preventDefault(); list.find((x) => x.hasAttribute("data-active"))?.click(); }
      return;
    }
    const walk = (sel: string, items: string, back: string, on: string, go: (el: HTMLElement, box: HTMLElement) => void) => {
      const el = hit(e, items);
      const box = el?.closest<HTMLElement>(sel);
      if (!el || !box) return;
      const list = usable(all(box, items));
      const i = step(e.key, list.indexOf(el), list.length, back, on);
      if (i < 0 || !list[i]) return;
      e.preventDefault();
      go(list[i], box);
      list[i].focus();
    };
    walk('[data-r~="rows"]', ".r-pick", "ArrowUp", "ArrowDown", (el, box) => pickRow(box, el));
    walk('[data-r~="tabs"]', '[role="tab"]', "ArrowLeft", "ArrowRight", pickTab);
    walk('[data-r~="menu"]', ".r-item", "ArrowUp", "ArrowDown", () => {});
    if (e.key === "Escape") {
      const el = hit(e, "[data-armed]");
      if (el) disarm(el);
      all(document, ".r-tipped:is(:hover, :focus-within)").forEach((t) => {
        t.setAttribute("data-hush", "");
        const back = () => { t.removeAttribute("data-hush"); t.removeEventListener("pointerleave", back); t.removeEventListener("focusout", back); };
        t.addEventListener("pointerleave", back);
        t.addEventListener("focusout", back);
      });
    }
    if ((e.key === " " || e.key === "Enter") && !e.repeat) { const el = hit(e, '[data-r~="hold"]'); if (el) { e.preventDefault(); hold(el); } }
  });

  // Escape closes what is open first. With nothing open it means Stop. This listens
  // before anything else has had a chance to close, disarm or clear.
  addEventListener("keydown", (e) => {
    if (e.key !== "Escape" || document.querySelector(":popover-open, dialog[open], [data-armed], [data-typing]")) return;
    document.querySelector<HTMLButtonElement>('[data-r~="stop"]:not(:disabled)')?.click();
  }, true);

  // toggle events don't bubble, so listen on the way down
  document.addEventListener("toggle", onToggle, true);
  document.addEventListener("beforetoggle", onBeforeToggle, true);
  document.addEventListener("input", (e) => { const pal = hit(e, '[data-r~="palette"]'); if (pal) filter(pal); });

  document.addEventListener("pointerdown", (e) => { const el = hit(e, '[data-r~="hold"]'); if (el && e.button === 0) hold(el); });
  // Letting go, losing the pointer, the focus or the page all mean stop.
  const drop = () => hold(null);
  for (const name of ["pointerup", "pointercancel", "keyup", "visibilitychange", "contextmenu"]) document.addEventListener(name, drop);
  // Only its own: pressing the button also takes focus away from whatever had it.
  for (const name of ["pointerout", "focusout"]) document.addEventListener(name, (e) => { if (held && e.target === held) drop(); });
  addEventListener("blur", drop);
}
