"use client";

import { useEffect, useRef } from "react";
import { installOgClock } from "./ogClock";
import { IPSE_DAYS_CSV } from "./ipseData";

// The ipse cover, live: a cross-section of a trunk with one ring per day of the K1's
// life, the same rings as the PDF's title page (paper/ipse/figures/figs.typ, `rings`).
// Width is the distance walked that day, wobble the day's gyro RMS (kept by every
// later ring), color the day's motor temperature, and a day with no record draws no
// line. The rings grow out from the orange pith one day at a time to the bark, then
// rest; only the bark breathes, faintly.
const C = {
  bg: "#0b0907",
  surface: "#15110d",
  line: "#2a2119",
  lineHi: "#4a3a2a",
  label: "#a08d70",
  text: "#e8e1d2",
  sel: "#ff5f00",
};

type Day = { date: string; state: string; dist: number | null; gyro: number | null; temp: number | null };
const num = (s: string) => (s === "" ? null : Number(s));
const DAYS: Day[] = IPSE_DAYS_CSV.trim()
  .split("\n")
  .slice(1)
  .map((l) => {
    const [date, state, dist, gyro, temp] = l.split(",");
    return { date, state, dist: num(dist), gyro: num(gyro), temp: num(temp) };
  });
const TOTAL_M = DAYS.reduce((s, d) => s + (d.dist ?? 0), 0);
const RECORDED = DAYS.filter((d) => d.state !== "none").length;

// geometry in trunk units (radius 1), exactly as figs.typ: widths, then cumulative wobble
const N = 240;
const TAU = Math.PI * 2;
const RAW = DAYS.map((d) => (d.state === "none" ? 0.03 : d.dist === null ? 0.07 : 0.07 + 0.3 * Math.log(1 + d.dist / 3)));
const K = 1 / RAW.reduce((s, x) => s + x, 0);
const RADII: number[] = [];
const SHAPES: Float32Array[] = []; // per ring, the radius at each of N angles
const BARK = new Float32Array(N);
{
  let off = new Float32Array(N);
  let r = 0;
  const radius = 6.0; // figs.typ draws in cm at radius 6; wobble amplitudes are in those units
  DAYS.forEach((d, i) => {
    const w = RAW[i] * K * radius;
    r += w;
    let rough = new Float32Array(N);
    if (d.gyro !== null) {
      const a = Math.min(d.gyro * 0.32, 0.35 * w);
      const ph = (j: number) => (i * 2.399963 * j + j * j * 0.7) % TAU;
      const next = new Float32Array(N);
      for (let n = 0; n < N; n++) {
        const th = (TAU * n) / N;
        const lo = Math.sin(3 * th + ph(3)) * 0.45 + Math.sin(5 * th + ph(5)) * 0.3 + Math.sin(2 * th + ph(2)) * 0.25;
        next[n] = off[n] * 0.99 + a * lo;
        rough[n] = a * 0.35 * (Math.sin(13 * th + ph(13)) * 0.5 + Math.sin(29 * th + ph(29)) * 0.3 + Math.sin(47 * th + ph(47)) * 0.2);
      }
      off = next;
    }
    const s = new Float32Array(N);
    for (let n = 0; n < N; n++) s[n] = (r + off[n] + rough[n]) / radius;
    RADII.push(r / radius);
    SHAPES.push(s);
  });
  for (let n = 0; n < N; n++) BARK[n] = (r + 0.07 + off[n]) / radius;
}

function ringStyle(d: Day): { color: string; width: number } | null {
  if (d.state === "none") return null;
  if (d.state === "noted") return { color: C.lineHi, width: 0.6 };
  if (d.temp !== null) {
    const k = Math.min(1, Math.max(0, (d.temp - 25) / 25));
    const mix = (a: number, b: number) => Math.round(a + (b - a) * k);
    // label (#a08d70) to sel (#ff5f00)
    return { color: `rgb(${mix(0xa0, 0xff)},${mix(0x8d, 0x5f)},${mix(0x70, 0x00)})`, width: 1.1 };
  }
  return { color: "rgba(160,141,112,0.75)", width: 0.7 };
}

// timeline, seconds: a recorded day takes longer to lay down than an empty one
const T0 = 0.5;
const STARTS: number[] = [];
{
  let t = T0;
  for (const d of DAYS) {
    STARTS.push(t);
    t += d.state === "none" ? 0.022 : 0.085;
  }
}
const T_GROW = 0.45; // each ring eases out from the one before it
const T_DONE = STARTS[STARTS.length - 1] + T_GROW;

const ease = (t: number) => {
  const k = Math.min(1, Math.max(0, t));
  return 1 - Math.pow(1 - k, 3);
};

export function GrowthRings({ og = false }: { og?: boolean }) {
  const ref = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const canvas = ref.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    const reduce = !og && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const mono = "'IBM Plex Mono', ui-monospace, monospace";

    let raf = 0;
    let start = performance.now();
    let onScreen = true;
    let tabOn = document.visibilityState === "visible";
    let running = false;

    const path = (cx: number, cy: number, R: number, shape: Float32Array, scale: number, from: Float32Array | null, breathe = 0) => {
      ctx.beginPath();
      for (let n = 0; n <= N; n++) {
        const i = n % N;
        const th = (TAU * i) / N;
        const base = from ? from[i] + (shape[i] - from[i]) * scale : shape[i] * scale;
        const rr = R * (base + breathe * Math.sin(3 * th + 1.1));
        const x = cx + rr * Math.cos(th);
        const y = cy - rr * Math.sin(th);
        if (n === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.closePath();
    };

    function draw(now: number) {
      if (!canvas || !ctx) return;
      const dpr = window.devicePixelRatio || 1;
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) {
        canvas.width = Math.round(w * dpr);
        canvas.height = Math.round(h * dpr);
      }
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.fillStyle = C.bg;
      ctx.fillRect(0, 0, w, h);

      const time = reduce ? T_DONE + 1 : (now - start) / 1000;
      // the trunk sits behind the title, centered, and the rings stay quiet under the text
      const R = Math.min(h * 0.44, w * 0.44);
      const cx = w / 2;
      const cy = h * 0.49;
      const quiet = 0.62;

      // the cut face and the bark, once the last day is in
      const barkIn = ease((time - T_DONE + 0.2) / 0.8);
      const breathe = reduce || og ? 0 : 0.006 * Math.sin(Math.max(0, time - T_DONE) * 0.55) * barkIn;
      if (barkIn > 0) {
        path(cx, cy, R, BARK, 1, null, breathe);
        ctx.globalAlpha = barkIn;
        ctx.fillStyle = C.surface;
        ctx.fill();
        ctx.strokeStyle = C.lineHi;
        ctx.lineWidth = 2.4;
        ctx.stroke();
        ctx.globalAlpha = 1;
      }

      let prev: Float32Array | null = null;
      for (let i = 0; i < DAYS.length; i++) {
        const k = ease((time - STARTS[i]) / T_GROW);
        const shape = SHAPES[i];
        const from = prev;
        prev = shape;
        if (k <= 0) break;
        const st = ringStyle(DAYS[i]);
        if (!st) continue;
        path(cx, cy, R, shape, k, from, i === DAYS.length - 1 ? breathe : 0);
        ctx.globalAlpha = k * quiet;
        ctx.strokeStyle = st.color;
        ctx.lineWidth = st.width;
        ctx.stroke();
      }
      ctx.globalAlpha = 1;

      // the pith: day one
      ctx.fillStyle = C.sel;
      ctx.beginPath();
      ctx.arc(cx, cy, Math.max(2.2, R * 0.012), 0, TAU);
      ctx.fill();

      // a caption, as on the title page, once the trunk is whole
      const capIn = ease((time - T_DONE) / 1.0);
      if (capIn > 0) {
        const y = h - 46;
        const x = 24;
        ctx.globalAlpha = capIn;
        ctx.font = `400 10px ${mono}`;
        ctx.textAlign = "left";
        ctx.fillStyle = C.label;
        ctx.fillText(`ONE RING PER DAY OF THE K1 · ${DAYS.length} DAYS · ${RECORDED} WITH A RECORD`, x, y);
        ctx.font = `500 11px ${mono}`;
        ctx.fillStyle = C.sel;
        ctx.fillText(`${Math.round(TOTAL_M)} M WALKED`, x, y + 16);
        ctx.textAlign = "left";
        ctx.globalAlpha = 1;
      }

      if (!og && !reduce && onScreen && tabOn) raf = requestAnimationFrame(draw);
      else running = false;
    }
    const resume = () => {
      if (og || reduce || running || !onScreen || !tabOn) return;
      running = true;
      raf = requestAnimationFrame(draw);
    };
    const io = new IntersectionObserver(([e]) => {
      onScreen = e.isIntersecting;
      resume();
    });
    io.observe(canvas);
    const onVis = () => {
      tabOn = document.visibilityState === "visible";
      resume();
    };
    document.addEventListener("visibilitychange", onVis);
    const onResize = () => reduce && requestAnimationFrame(draw);
    window.addEventListener("resize", onResize);

    const uninstall = og
      ? installOgClock(
          () => {
            start = 0;
          },
          (ms) => draw(ms),
        )
      : null;
    if (!og) {
      running = true;
      raf = requestAnimationFrame(draw);
    }
    return () => {
      uninstall?.();
      cancelAnimationFrame(raf);
      io.disconnect();
      document.removeEventListener("visibilitychange", onVis);
      window.removeEventListener("resize", onResize);
    };
  }, [og]);

  return <canvas ref={ref} className="post-cover-canvas" aria-hidden="true" />;
}
