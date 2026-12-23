// The view of the arm: drawing, light, camera and picking. It knows nothing about the page.
import * as THREE from "three";
import { LineSegments2 } from "three/examples/jsm/lines/LineSegments2.js";
import { LineSegmentsGeometry } from "three/examples/jsm/lines/LineSegmentsGeometry.js";
import { LineMaterial } from "three/examples/jsm/lines/LineMaterial.js";
import { joints } from "./arm";
import { Limb } from "./limb";

export type Grab = number | "tip" | null;
const RADII = [190, 118, 122, 74, 78, 66];

export function scene(el: HTMLElement) {
  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  el.append(renderer.domElement);
  const world = new THREE.Scene(), cam = new THREE.PerspectiveCamera(24, 1, 50, 12000);
  const key = new THREE.DirectionalLight(0xffffff, 1.5), sky = new THREE.HemisphereLight(0xffffff, 0x6b5a44, 1.5);
  key.position.set(-500, 900, 900); world.add(key, sky);

  const line = (width: number, opacity = 1, top = false) => new LineMaterial({ linewidth: width, transparent: opacity < 1 || top, opacity, depthTest: !top, depthWrite: false });
  const body = new THREE.MeshLambertMaterial({ polygonOffset: true, polygonOffsetFactor: 2, polygonOffsetUnits: 2 });
  const ring = new THREE.MeshBasicMaterial();
  const ink = line(1.3), ghostInk = line(1, 0.55), floorInk = line(1), dropInk = line(1, 0.8), rangeInk = line(1.25, 0.8, true), sweepInk = line(2.5, 1, true), pathInk = line(1.5, 0.9, true);
  const unseen = new THREE.MeshBasicMaterial({ colorWrite: false, depthWrite: false });
  const arm = new Limb({ body, edge: ink, ring }), ghost = new Limb({ body: unseen, edge: ghostInk });
  world.add(arm.root, ghost.root);

  const strokes = (mat: LineMaterial) => { const l = new LineSegments2(new LineSegmentsGeometry(), mat); l.frustumCulled = false; l.visible = false; return l; };
  const set = (l: LineSegments2, pts: number[]) => { l.geometry.dispose(); l.geometry = new LineSegmentsGeometry(); if (pts.length) l.geometry.setPositions(pts); l.visible = pts.length > 0; };
  const floor = strokes(floorInk), drop = strokes(dropInk), range = strokes(rangeInk), sweep = strokes(sweepInk), path = strokes(pathInk);
  world.add(floor, drop, path);
  range.renderOrder = 1; sweep.renderOrder = 2; path.renderOrder = 3;
  // Rings on the table every 250 mm, so distance can be read off the picture.
  const rings: number[] = [];
  for (const r of [250, 500, 750]) for (let k = 0; k < 120; k++) for (const a of [k, k + 1]) rings.push(Math.cos((a * Math.PI) / 60) * r, 0, Math.sin((a * Math.PI) / 60) * r);
  set(floor, rings);

  let yaw = -0.42, pitch = 0.2, dirty = true, lamp = new THREE.Color(), glow = 1, wash = new THREE.Color();
  const paint = () => {
    const css = getComputedStyle(el), c = (n: string) => new THREE.Color(css.getPropertyValue(`--rhym-${n}`).trim());
    const light = c("bg").getHSL({ h: 0, s: 0, l: 0 }).l > 0.4, hc = c("bg").getHex() === 0;
    body.color = hc ? c("bg") : light ? c("line") : c("faint"); ink.color = c("text"); ghostInk.color = c("label"); floorInk.color = c("line"); dropInk.color = c("label");
    rangeInk.color = c("label"); sweepInk.color = c("text"); pathInk.color = c("label"); wash = c("surface"); dirty = true;
  };
  const aim = () => {
    const w = el.clientWidth, h = el.clientHeight; if (!w || !h) return;
    renderer.setSize(w, h); cam.aspect = w / h;
    const t = Math.tan((cam.fov * Math.PI) / 360), far = Math.max(860 / (2 * t), 1240 / (2 * t * cam.aspect));
    const to = new THREE.Vector3(215, 290, 0);
    cam.position.set(to.x + far * Math.sin(yaw) * Math.cos(pitch), to.y + far * Math.sin(pitch), far * Math.cos(yaw) * Math.cos(pitch));
    cam.lookAt(to); cam.updateProjectionMatrix(); cam.updateMatrixWorld(); dirty = true;
  };
  const size = new ResizeObserver(aim), theme = new MutationObserver(paint), sun = matchMedia("(prefers-color-scheme: light)");
  size.observe(el); aim(); paint();
  theme.observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
  sun.addEventListener("change", paint);

  // A browser may drop the drawing when it runs short. Hide it until it comes back; the sliders still work.
  renderer.domElement.addEventListener("webglcontextlost", () => (renderer.domElement.style.visibility = "hidden"));
  renderer.domElement.addEventListener("webglcontextrestored", () => { renderer.domElement.style.visibility = ""; dirty = true; });

  const ray = new THREE.Raycaster(), ndc = new THREE.Vector2();
  const point = (x: number, y: number) => { const r = renderer.domElement.getBoundingClientRect(); ndc.set(((x - r.left) / r.width) * 2 - 1, 1 - ((y - r.top) / r.height) * 2); ray.setFromCamera(ndc, cam); };
  const toScreen = (p: THREE.Vector3) => { const v = p.clone().project(cam); return new THREE.Vector2((v.x * el.clientWidth) / 2, (-v.y * el.clientHeight) / 2); };
  const tip = new THREE.Vector3();

  return {
    canvas: renderer.domElement,
    /** What is under the pointer, and exactly where. */
    pick(x: number, y: number): { grab: Grab; at: THREE.Vector3 } | null {
      point(x, y); const hit = ray.intersectObjects(arm.parts, false)[0];
      return hit && hit.object.userData.grab !== -1 ? { grab: hit.object.userData.grab, at: hit.point } : null;
    },
    /** Degrees joint i should turn for the pointer to keep hold of a point. */
    turn(i: number, at: THREE.Vector3, dx: number, dy: number): number {
      const s = toScreen(at.clone().add(arm.slide(i, at))).sub(toScreen(at)), len = Math.max(s.length(), 0.9);
      return s.length() < 0.05 ? dx * 0.4 : (s.x * dx + s.y * dy) / (s.length() * len);
    },
    /** Where the pointer is, on a plane facing the camera through p. */
    onPlane(x: number, y: number, p: THREE.Vector3) { point(x, y); const n = cam.getWorldDirection(new THREE.Vector3()); return ray.ray.intersectPlane(new THREE.Plane().setFromNormalAndCoplanarPoint(n, p), new THREE.Vector3()); },
    tip: (q: number[]) => ghost.pose(q).tipAt().clone(),
    reach: (goal: THREE.Vector3, q: number[]) => { goal.y = Math.max(8, goal.y); return ghost.reach(goal, q); },
    orbit(dx: number, dy: number) { yaw = Math.max(-1.5, Math.min(1.5, yaw - dx * 0.006)); pitch = Math.max(0.02, Math.min(1.3, pitch + dy * 0.006)); aim(); },
    reset() { yaw = -0.42; pitch = 0.2; aim(); },
    light(color: string) { lamp = new THREE.Color(color); dirty = true; },
    breathe(v: number) { if (Math.abs(v - glow) > 0.004) { glow = v; dirty = true; } },
    trace(pts: THREE.Vector3[]) { set(path, pts.slice(1).flatMap((p, i) => [...pts[i].toArray(), ...p.toArray()])); dirty = true; },
    show(at: number[], to: number[], on: number | null) {
      arm.pose(at).tipAt(tip); const away = at.some((a, i) => Math.abs(a - to[i]) > 0.4);
      ghost.pose(to); ghost.root.visible = away;
      set(drop, [tip.x, tip.y, tip.z, tip.x, 0, tip.z, tip.x - 14, 0, tip.z, tip.x + 14, 0, tip.z, tip.x, 0, tip.z - 14, tip.x, 0, tip.z + 14]);
      if (on !== null) {
        const j = joints[on], r = RADII[on]; arm.mounts[on].add(range, sweep);
        const tick = (d: number) => [...arm.arc(on, d, d + 0.01, r - 7).slice(0, 3), ...arm.arc(on, d, d + 0.01, r + 7).slice(0, 3)];
        set(range, [...arm.arc(on, j.min, j.max, r), ...tick(j.min), ...tick(0), ...tick(j.max)]);
        set(sweep, Math.abs(at[on]) > 0.2 ? arm.arc(on, 0, at[on], r) : []);
      } else { range.visible = false; sweep.visible = false; }
      dirty = true; return tip.clone();
    },
    dispose() { size.disconnect(); theme.disconnect(); sun.removeEventListener("change", paint); world.traverse((o) => { if (o instanceof THREE.Mesh) o.geometry.dispose(); }); renderer.dispose(); renderer.domElement.remove(); },
    draw() { if (!dirty) return; dirty = false; ring.color.copy(wash).lerp(lamp, glow); renderer.render(world, cam); },
  };
}
