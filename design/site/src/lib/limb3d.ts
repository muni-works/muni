// The limb in 3D, built from plates and cylinders after the muni.works render.
// Same joints and lengths as lib/arm.ts, with a longer hand. Millimeters; Y is up.
import * as THREE from "three";
import { LineSegments2 } from "three/examples/jsm/lines/LineSegments2.js";
import { LineSegmentsGeometry } from "three/examples/jsm/lines/LineSegmentsGeometry.js";
import { LineMaterial } from "three/examples/jsm/lines/LineMaterial.js";
import { joints } from "./arm";

const RAD = Math.PI / 180;
export const HAND = 170;
type Axis = "y" | "z";
const axes: Axis[] = ["y", "z", "z", "y", "z", "y"];

/** The outline around two circles: a link seen from the side. */
function hull(y0: number, r0: number, y1: number, r1: number): THREE.Shape {
  const s = new THREE.Shape(), a = Math.asin((r0 - r1) / (y1 - y0));
  s.absarc(0, y1, r1, a, Math.PI - a, false);
  s.absarc(0, y0, r0, Math.PI - a, 2 * Math.PI + a, false);
  return s;
}
const slot = (y0: number, y1: number, r: number) => { const p = new THREE.Path(); p.absarc(0, y1, r, 0, Math.PI, false); p.absarc(0, y0, r, Math.PI, 2 * Math.PI, false); return p; };
const plate = (s: THREE.Shape, thick: number, z = 0) => new THREE.ExtrudeGeometry(s, { depth: thick, bevelEnabled: false, curveSegments: 20 }).translate(0, 0, z - thick / 2);
const tube = (r0: number, r1: number, y0: number, y1: number) => new THREE.CylinderGeometry(r1, r0, y1 - y0, 40).translate(0, (y0 + y1) / 2, 0);
const pin = (r: number, w: number) => new THREE.CylinderGeometry(r, r, w, 32).rotateX(Math.PI / 2);
const block = (w: number, h: number, d: number, x: number, y: number, z = 0) => new THREE.BoxGeometry(w, h, d).translate(x, y, z);

export interface Looks { body: THREE.Material; edge: LineMaterial; ring?: THREE.Material }

export class Limb {
  root = new THREE.Group();
  pivots: THREE.Group[] = []; // turns with the joint
  mounts: THREE.Object3D[] = []; // what each joint turns in
  parts: THREE.Mesh[] = []; // userData.grab: joint index, or "tip"
  tip = new THREE.Object3D();
  edges: LineSegments2[] = [];

  constructor(private looks: Looks) {
    const at = [0, 180, 340, 130, 170, 0];
    let parent: THREE.Object3D = this.root;
    axes.forEach((_, i) => {
      const mount = new THREE.Group(), pivot = new THREE.Group();
      mount.position.y = at[i]; mount.add(pivot); parent.add(mount);
      this.mounts.push(mount); this.pivots.push(pivot); parent = pivot;
    });
    const [j1, j2, j3, j4, j5, j6] = this.pivots;
    this.add(this.root, -1, tube(150, 150, 0, 12), tube(92, 92, 12, 62));
    const cheek = new THREE.Shape(); cheek.moveTo(-84, 78); cheek.lineTo(84, 78); cheek.lineTo(84, 180); cheek.absarc(0, 180, 84, 0, Math.PI, false); cheek.closePath();
    const window = new THREE.Path(); window.absarc(26, 112, 13, -Math.PI / 2, Math.PI / 2, false); window.absarc(-26, 112, 13, Math.PI / 2, 1.5 * Math.PI, false); cheek.holes.push(window);
    this.add(j1, 0, tube(80, 80, 62, 78), plate(cheek, 16, 50), plate(cheek, 16, -50));
    const upper = hull(0, 70, 340, 74); upper.holes.push(slot(132, 216, 34));
    this.add(j2, 1, plate(upper, 76), pin(27, 128));
    const elbow = new THREE.Shape(); elbow.absarc(0, 0, 80, Math.PI * 0.94, Math.PI * 2.06, false); elbow.lineTo(46, 104); elbow.lineTo(-46, 104); elbow.closePath();
    this.add(j3, 2, plate(elbow, 16, 50), plate(elbow, 16, -50), block(92, 14, 116, 0, 97), tube(46, 46, 104, 130), pin(27, 128));
    this.add(j4, 3, tube(40, 40, 0, 26), block(76, 14, 92, 0, 33));
    const fork = hull(60, 34, 170, 46); this.add(j4, 3, plate(fork, 12, 38), plate(fork, 12, -38));
    this.add(j5, 4, tube(32, 32, 0, 64), pin(20, 98), pin(33, 62));
    this.add(j6, 5, tube(38, 38, 78, 92));
    if (looks.ring) { const ring = new THREE.Mesh(tube(40, 40, 64, 78), looks.ring); ring.userData.grab = 5; j6.add(ring); this.parts.push(ring); }
    else this.add(j6, 5, tube(40, 40, 64, 78));
    const finger = (s: number) => { const f = new THREE.Shape(); f.moveTo(s * 8, 92); f.lineTo(s * 34, 92); f.lineTo(s * 30, 128); f.lineTo(s * 14, HAND); f.lineTo(s * 6, HAND); f.lineTo(s * 8, 120); f.closePath(); return plate(f, 26); };
    this.add(j6, "tip", finger(1), finger(-1));
    this.tip.position.y = HAND; j6.add(this.tip);
  }

  private add(to: THREE.Object3D, grab: number | "tip", ...geos: THREE.BufferGeometry[]) {
    for (const g of geos) {
      const m = new THREE.Mesh(g, this.looks.body); m.userData.grab = grab; to.add(m); this.parts.push(m);
      const e = new LineSegments2(new LineSegmentsGeometry().fromEdgesGeometry(new THREE.EdgesGeometry(g, 24)), this.looks.edge);
      e.raycast = () => {}; to.add(e); this.edges.push(e);
    }
  }

  pose(q: number[]) {
    this.pivots.forEach((p, i) => { if (axes[i] === "y") p.rotation.y = q[i] * RAD; else p.rotation.z = -q[i] * RAD; });
    this.root.updateMatrixWorld(true);
    return this;
  }
  tipAt(out = new THREE.Vector3()) { return this.tip.getWorldPosition(out); }

  /** Which way a point on the arm moves as joint i turns, in mm per degree. */
  slide(i: number, p: THREE.Vector3): THREE.Vector3 {
    const m = this.mounts[i].matrixWorld, c = new THREE.Vector3().setFromMatrixPosition(m);
    const axis = (axes[i] === "y" ? new THREE.Vector3(0, 1, 0) : new THREE.Vector3(0, 0, -1)).transformDirection(m);
    return axis.cross(p.clone().sub(c)).multiplyScalar(RAD);
  }

  /** Bring the tip toward a point by turning the base, shoulder, elbow and wrist. */
  reach(goal: THREE.Vector3, q: number[]): number[] {
    const out = [...q], use = [0, 1, 2, 4], tip = new THREE.Vector3(), damp = 6;
    for (let k = 0; k < 14; k++) {
      this.pose(out).tipAt(tip);
      const e = goal.clone().sub(tip); if (e.length() < 0.5) break; e.clampLength(0, 60);
      const J = use.map((i) => this.slide(i, tip));
      const s = (a: "x" | "y" | "z", b: "x" | "y" | "z") => J.reduce((n, v) => n + v[a] * v[b], a === b ? damp : 0);
      const w = e.applyMatrix3(new THREE.Matrix3(s("x", "x"), s("x", "y"), s("x", "z"), s("y", "x"), s("y", "y"), s("y", "z"), s("z", "x"), s("z", "y"), s("z", "z")).invert());
      use.forEach((i, n) => (out[i] = Math.max(joints[i].min, Math.min(joints[i].max, out[i] + J[n].dot(w)))));
    }
    return out;
  }

  /** Points on a joint's arc, for drawing its range around it. */
  arc(i: number, from: number, to: number, r: number): number[] {
    const n = Math.max(2, Math.ceil(Math.abs(to - from) / 3)), pts: number[] = [], z = axes[i] === "z" ? 66 : 0, y = [70, 0, 0, 14, 0, 71][i];
    const p = (d: number) => { const a = d * RAD; return axes[i] === "y" ? [Math.cos(a) * r, y, -Math.sin(a) * r] : [Math.sin(a) * r, Math.cos(a) * r, z]; };
    for (let k = 0; k < n; k++) pts.push(...p(from + ((to - from) * k) / n), ...p(from + ((to - from) * (k + 1)) / n));
    return pts;
  }
}
