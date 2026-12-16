const AZIMUTH = 45;
const ELEVATION = 30;
const SHADES = 4;
const RADIANS = Math.PI / 180;
const UNIT = Math.sqrt(1.6);
function cameraOf({ scale, azimuth = AZIMUTH, elevation = ELEVATION }) {
    const a = azimuth * RADIANS;
    const e = elevation * RADIANS;
    return { sinA: Math.sin(a), cosA: Math.cos(a), sinE: Math.sin(e), cosE: Math.cos(e), k: scale * UNIT };
}
function iso([x, y, z], projection) {
    const { origin } = projection;
    const { sinA, cosA, sinE, cosE, k } = cameraOf(projection);
    return [origin[0] + (x * sinA - y * cosA) * k, origin[1] + ((x * cosA + y * sinA) * sinE - z * cosE) * k];
}
function towardViewer(projection) {
    const { sinA, cosA } = cameraOf(projection);
    return [cosA, sinA];
}
function depthOf([x, y, z], projection) {
    const { sinA, cosA, sinE, cosE } = cameraOf(projection);
    return (x * cosA + y * sinA) * cosE + z * sinE;
}
const tenth = (value) => {
    const text = (Math.round(value * 10) / 10).toFixed(1).replace(/\.0$/, "");
    return text === "-0" ? "0" : text;
};
function pathOf(points, closed = false) {
    if (!points.length)
        return "";
    return points.map(([x, y], at) => `${at ? "L" : "M"}${tenth(x)} ${tenth(y)}`).join("") + (closed ? "Z" : "");
}
const joinPaths = (paths) => paths.filter(Boolean).join("");
function roundedPlan({ x, y, w, d, r }, steps = 8) {
    const radius = Math.max(0, Math.min(r, w / 2, d / 2));
    const corners = [
        [x + w - radius, y + radius, -90],
        [x + w - radius, y + d - radius, 0],
        [x + radius, y + d - radius, 90],
        [x + radius, y + radius, 180],
    ];
    const out = [];
    for (const [cx, cy, start] of corners) {
        const count = radius > 0 ? steps : 0;
        for (let step = 0; step <= count; step++) {
            const angle = (start + (count ? (90 * step) / count : 45)) * RADIANS;
            out.push([cx + radius * Math.cos(angle), cy + radius * Math.sin(angle)]);
        }
    }
    return out;
}
function signedArea(points) {
    let area = 0;
    for (let index = 0; index < points.length; index++) {
        const [ax, ay] = points[index];
        const [bx, by] = points[(index + 1) % points.length];
        area += ax * by - bx * ay;
    }
    return area / 2;
}
const oriented = (points) => (signedArea(points) < 0 ? [...points].reverse() : points);
function convexHull(points) {
    const sorted = [...points].sort((a, b) => a[0] - b[0] || a[1] - b[1]);
    if (sorted.length < 3)
        return sorted;
    const cross = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    const lower = [];
    for (const point of sorted) {
        while (lower.length >= 2 && cross(lower[lower.length - 2], lower[lower.length - 1], point) <= 0)
            lower.pop();
        lower.push(point);
    }
    const upper = [];
    for (let index = sorted.length - 1; index >= 0; index--) {
        const point = sorted[index];
        while (upper.length >= 2 && cross(upper[upper.length - 2], upper[upper.length - 1], point) <= 0)
            upper.pop();
        upper.push(point);
    }
    return [...lower.slice(0, -1), ...upper.slice(0, -1)];
}
function runsOf(flags, want) {
    const count = flags.length;
    const runs = [];
    const start = flags.findIndex((flag, index) => flag !== flags[(index + count - 1) % count]);
    if (start < 0)
        return flags[0] === want ? [Array.from({ length: count + 1 }, (_, index) => index % count)] : [];
    let run = null;
    for (let step = 0; step < count; step++) {
        const index = (start + step) % count;
        if (flags[index] === want) {
            if (!run)
                run = [index];
            run.push((index + 1) % count);
        }
        else if (run) {
            runs.push(run);
            run = null;
        }
    }
    if (run)
        runs.push(run);
    return runs;
}
function extrude(ring, z, height, projection, options = {}) {
    const convex = options.convex ?? true;
    const count = ring.length;
    const counter = signedArea(ring) > 0;
    const [vx, vy] = towardViewer(projection);
    const { sinA, cosA } = cameraOf(projection);
    const normals = ring.map(([ax, ay], index) => {
        const [bx, by] = ring[(index + 1) % count];
        const dx = bx - ax;
        const dy = by - ay;
        const length = Math.hypot(dx, dy) || 1;
        return (counter ? [dy / length, -dx / length] : [-dy / length, dx / length]);
    });
    const facing = normals.map(([nx, ny]) => nx * vx + ny * vy > 1e-9);
    const top = ring.map(([x, y]) => iso([x, y, z + height], projection));
    const bottom = ring.map(([x, y]) => iso([x, y, z], projection));
    const outline = [];
    const crease = [];
    for (const run of runsOf(facing, false))
        outline.push(pathOf(run.map((index) => top[index])));
    for (const run of runsOf(facing, true)) {
        crease.push(pathOf(run.map((index) => top[index])));
        if (height > 0)
            outline.push(pathOf(run.map((index) => bottom[index])));
    }
    if (height > 0) {
        for (let index = 0; index < count; index++) {
            if (facing[(index + count - 1) % count] !== facing[index])
                outline.push(pathOf([top[index], bottom[index]]));
        }
    }
    let fill;
    if (convex) {
        fill = pathOf(convexHull([...top, ...bottom]), true);
    }
    else {
        const parts = [pathOf(oriented(top), true), pathOf(oriented(bottom), true)];
        for (let index = 0; index < count; index++) {
            if (!facing[index])
                continue;
            const next = (index + 1) % count;
            parts.push(pathOf(oriented([top[index], top[next], bottom[next], bottom[index]]), true));
        }
        fill = parts.join("");
    }
    const buckets = Array.from({ length: SHADES }, () => []);
    if (height > 0) {
        const [lx, ly] = [-sinA, cosA];
        for (let index = 0; index < count; index++) {
            if (!facing[index])
                continue;
            const [nx, ny] = normals[index];
            const lit = (nx * lx + ny * ly + 1) / 2;
            const shade = Math.min(SHADES - 1, Math.max(0, Math.floor(lit * SHADES)));
            const next = (index + 1) % count;
            buckets[shade].push(pathOf(oriented([top[index], top[next], bottom[next], bottom[index]]), true));
        }
    }
    let bevel;
    if (options.bevel && options.bevel > 0) {
        const by = options.bevel;
        const inset = ring.map(([x, y], index) => {
            const [ax, ay] = normals[(index + count - 1) % count];
            const [bx, by2] = normals[index];
            const mx = ax + bx;
            const my = ay + by2;
            const length = Math.hypot(mx, my) || 1;
            return [x - (mx / length) * by, y - (my / length) * by];
        });
        const insetTop = inset.map(([x, y]) => iso([x, y, z + height], projection));
        bevel = runsOf(facing, true)
            .map((run) => pathOf([top[run[0]], ...run.slice(1, -1).map((index) => insetTop[index]), top[run[run.length - 1]]]))
            .join("");
    }
    return {
        fill,
        outline: outline.join(""),
        crease: crease.join(""),
        top: pathOf(oriented(top), true),
        shades: buckets.map((paths) => paths.join("")),
        bevel,
    };
}
const ringOf = (plan, steps = 8) => roundedPlan(plan, steps);
function slabOf(plan, z, height, projection, steps = 8, bevel = 0) {
    return extrude(ringOf(plan, steps), z, height, projection, { convex: true, bevel });
}
function circleRing(cx, cy, radius, steps = 40) {
    return Array.from({ length: steps }, (_, step) => {
        const angle = (step / steps) * Math.PI * 2;
        return [cx + radius * Math.cos(angle), cy + radius * Math.sin(angle)];
    });
}
function cylinder(cx, cy, radius, z, height, projection, steps = 32, bevel = 0) {
    return extrude(circleRing(cx, cy, radius, steps), z, height, projection, { convex: true, bevel });
}
const insetPlan = ({ x, y, w, d, r }, by) => ({ x: x + by, y: y + by, w: w - by * 2, d: d - by * 2, r: Math.max(0, r - by) });
function onTop(points, z, projection, closed = false) {
    return pathOf(points.map(([x, y]) => iso([x, y, z], projection)), closed);
}
const planOutline = (plan, z, projection, steps = 8) => onTop(ringOf(plan, steps), z, projection, true);
const lineOnTop = (from, to, z, projection) => onTop([from, to], z, projection);
const segment = (from, to, projection) => pathOf([iso(from, projection), iso(to, projection)]);
const rise = (at, from, to, projection) => segment([at[0], at[1], from], [at[0], at[1], to], projection);
const ring = (cx, cy, radius, z, projection, steps = 40) => onTop(circleRing(cx, cy, radius, steps), z, projection, true);
const pointsAt = (points, projection) => points.map((point) => iso(point, projection));
function dotGrid(x, y, columns, rows, gap, z, projection) {
    const dots = [];
    for (let row = 0; row < rows; row++) {
        for (let column = 0; column < columns; column++)
            dots.push(iso([x + column * gap, y + row * gap, z], projection));
    }
    return dots;
}
function corners({ x, y, w, d }, inset = 0) {
    return [
        [x + inset, y + inset],
        [x + w - inset, y + inset],
        [x + inset, y + d - inset],
        [x + w - inset, y + d - inset],
    ];
}
function boxCorners({ x, y, w, d }, z0, z1) {
    const out = [];
    for (const px of [x, x + w])
        for (const py of [y, y + d])
            for (const z of [z0, z1])
                out.push([px, py, z]);
    return out;
}
function knurl(cx, cy, radius, z0, z1, count, projection, inset = 0.4) {
    const [vx, vy] = towardViewer(projection);
    const lines = [];
    for (let index = 0; index < count; index++) {
        const angle = (index / count) * Math.PI * 2;
        const nx = Math.cos(angle);
        const ny = Math.sin(angle);
        if (nx * vx + ny * vy < 0.15)
            continue;
        lines.push(segment([cx + radius * nx, cy + radius * ny, z0 + inset], [cx + radius * nx, cy + radius * ny, z1 - inset], projection));
    }
    return lines.join("");
}
function sideArc(cx, cy, radius, z, projection, steps = 24) {
    const [vx, vy] = towardViewer(projection);
    const facing = Math.atan2(vy, vx);
    const points = [];
    for (let step = 0; step <= steps; step++) {
        const angle = facing - Math.PI / 2 + (step / steps) * Math.PI;
        points.push(iso([cx + radius * Math.cos(angle), cy + radius * Math.sin(angle), z], projection));
    }
    return pathOf(points);
}
function ringSeam(ring, z, projection) {
    const count = ring.length;
    const counter = signedArea(ring) > 0;
    const [vx, vy] = towardViewer(projection);
    const facing = ring.map(([ax, ay], index) => {
        const [bx, by] = ring[(index + 1) % count];
        const dx = bx - ax;
        const dy = by - ay;
        const [nx, ny] = counter ? [dy, -dx] : [-dy, dx];
        return nx * vx + ny * vy > 1e-9;
    });
    return runsOf(facing, true).map((run) => pathOf(run.map((index) => iso([ring[index][0], ring[index][1], z], projection)))).join("");
}
const sideSeam = (plan, z, projection, steps = 8) => ringSeam(ringOf(plan, steps), z, projection);
function sideRing(center, radius, axis, projection, steps = 20) {
    const [px, py, pz] = center;
    const points = [];
    for (let step = 0; step < steps; step++) {
        const angle = (step / steps) * Math.PI * 2;
        const u = radius * Math.cos(angle);
        const v = radius * Math.sin(angle);
        points.push(iso(axis === "x" ? [px, py + u, pz + v] : [px + u, py, pz + v], projection));
    }
    return pathOf(points, true);
}
function coil(from, to, center, radius, turns, axis, projection, perTurn = 16) {
    const count = Math.max(1, Math.round(turns * perTurn));
    const back = [];
    const front = [];
    let run = [];
    let near = null;
    for (let index = 0; index <= count; index++) {
        const share = index / count;
        const angle = share * turns * Math.PI * 2;
        const u = radius * Math.cos(angle);
        const v = radius * Math.sin(angle);
        const along = from + (to - from) * share;
        const point = axis === "x" ? [along, center[0] + u, center[1] + v] : [center[0] + u, along, center[1] + v];
        const normal = axis === "x" ? [0, Math.cos(angle), Math.sin(angle)] : [Math.cos(angle), 0, Math.sin(angle)];
        const facing = depthOf(normal, projection) > 0;
        const flat = iso(point, projection);
        if (near === null)
            near = facing;
        if (facing !== near) {
            run.push(flat);
            (near ? front : back).push(pathOf(run));
            run = [flat];
            near = facing;
            continue;
        }
        run.push(flat);
    }
    if (run.length > 1)
        (near ? front : back).push(pathOf(run));
    return { back: back.join(""), front: front.join("") };
}
function topTicks(from, to, step, every, edge, z, lengths, projection, axis = "x") {
    const minor = [];
    const major = [];
    const first = Math.ceil(from / step) * step;
    for (let at = first, index = Math.round(first / step); at <= to + 1e-9; at += step, index++) {
        const big = index % every === 0;
        const length = big ? lengths[1] : lengths[0];
        const a = axis === "x" ? [at, edge] : [edge, at];
        const b = axis === "x" ? [at, edge + length] : [edge + length, at];
        (big ? major : minor).push(lineOnTop(a, b, z, projection));
    }
    return { minor: minor.join(""), major: major.join("") };
}
function sideTicks(from, to, step, every, face, top, lengths, projection, axis = "x") {
    const minor = [];
    const major = [];
    const first = Math.ceil(from / step) * step;
    for (let at = first, index = Math.round(first / step); at <= to + 1e-9; at += step, index++) {
        const big = index % every === 0;
        const length = big ? lengths[1] : lengths[0];
        const a = axis === "x" ? [at, face, top] : [face, at, top];
        const b = axis === "x" ? [at, face, top - length] : [face, at, top - length];
        (big ? major : minor).push(segment(a, b, projection));
    }
    return { minor: minor.join(""), major: major.join("") };
}
function radialTicks(cx, cy, radius, count, every, z, lengths, projection, from = 0, span = Math.PI * 2) {
    const minor = [];
    const major = [];
    const closed = Math.abs(span - Math.PI * 2) < 1e-9;
    const steps = closed ? count : count + 1;
    for (let index = 0; index < steps; index++) {
        const angle = from + (index / count) * span;
        const big = index % every === 0;
        const inner = radius - (big ? lengths[1] : lengths[0]);
        const sx = Math.sin(angle);
        const sy = -Math.cos(angle);
        (big ? major : minor).push(lineOnTop([cx + sx * inner, cy + sy * inner], [cx + sx * radius, cy + sy * radius], z, projection));
    }
    return { minor: minor.join(""), major: major.join("") };
}
const haloOf = (plan, z, height, projection) => slabOf(plan, z, height, projection).fill;
function axisVector(projection, [dx, dy, dz]) {
    const origin = iso([0, 0, 0], projection);
    const moved = iso([dx, dy, dz], projection);
    return [moved[0] - origin[0], moved[1] - origin[1]];
}
const fine = (value) => Math.round(value * 100) / 100;
function translateAlong(projection, by) {
    const [x, y] = axisVector(projection, by);
    return `translate(${fine(x)} ${fine(y)})`;
}
const thousandth = (value) => Math.round(value * 1000) / 1000;
function axesAt(at, z, projection) {
    const origin = iso([at[0], at[1], z], projection);
    const along = (point) => {
        const [px, py] = iso(point, projection);
        return [px - origin[0], py - origin[1]];
    };
    return { origin, x: along([at[0] + 1, at[1], z]), y: along([at[0], at[1] + 1, z]), z: along([at[0], at[1], z + 1]) };
}
const matrixOf = (u, v, origin) => `matrix(${thousandth(u[0])} ${thousandth(u[1])} ${thousandth(v[0])} ${thousandth(v[1])} ${thousandth(origin[0])} ${thousandth(origin[1])})`;
function holdStill(element, [dx, dy]) {
    const text = dx || dy ? `translate(${-dx} ${-dy})` : "";
    element.querySelectorAll("[data-hold]").forEach((node) => (text ? node.setAttribute("transform", text) : node.removeAttribute("transform")));
}
function topMatrix(at, z, projection, along = "x") {
    const { origin, x, y } = axesAt(at, z, projection);
    return along === "x" ? matrixOf(x, y, origin) : matrixOf([-y[0], -y[1]], x, origin);
}
function sideMatrix(at, z, projection, face) {
    const { origin, x, y, z: up } = axesAt(at, z, projection);
    const down = [-up[0], -up[1]];
    return face === "left" ? matrixOf(x, down, origin) : matrixOf([-y[0], -y[1]], down, origin);
}
function screenRise(height, projection) {
    const { cosE, k } = cameraOf(projection);
    return height * cosE * k;
}
function fitProjection(points, width, height, { pad = 24, headroom = 0, azimuth = AZIMUTH, elevation = ELEVATION } = {}) {
    const unit = { origin: [0, 0], scale: 1, azimuth, elevation };
    const flat = points.map((point) => iso(point, unit));
    const xs = flat.map(([x]) => x);
    const ys = flat.map(([, y]) => y);
    const left = Math.min(...xs);
    const right = Math.max(...xs);
    const up = Math.min(...ys);
    const down = Math.max(...ys);
    const scale = Math.min((width - pad * 2) / (right - left), (height - pad * 2 - headroom) / (down - up));
    return {
        origin: [width / 2 - ((left + right) / 2) * scale, headroom + (height - headroom) / 2 - ((up + down) / 2) * scale],
        scale,
        azimuth,
        elevation,
    };
}
const escape = (text) => text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const attrs = (pairs) => Object.entries(pairs)
    .filter(([, value]) => value !== undefined && value !== false)
    .map(([key, value]) => ` ${key}="${escape(String(value))}"`)
    .join("");
function solidSvg(paths, { tone = "hi", crease = "faint", halo = false, lit = false, flat = false, className, inner = "" } = {}) {
    const parts = [];
    if (halo)
        parts.push(`<path class="iso-halo" d="${paths.fill}"/>`);
    parts.push(`<path class="iso-fill" d="${paths.fill}"/>`);
    if (!flat) {
        paths.shades.forEach((d, shade) => {
            if (d)
                parts.push(`<path class="iso-shade" data-shade="${shade}" d="${d}"/>`);
        });
        parts.push(`<path class="iso-top" d="${paths.top}"/>`);
    }
    if (crease !== "none" && paths.crease)
        parts.push(`<path class="iso-line iso-crease" data-tone="${crease}" d="${paths.crease}"/>`);
    if (crease !== "none" && paths.bevel)
        parts.push(`<path class="iso-line iso-bevel" data-tone="${crease}" d="${paths.bevel}"/>`);
    if (inner)
        parts.push(inner);
    parts.push(`<path class="iso-line iso-edge" data-tone="${tone}" d="${paths.outline}"/>`);
    return `<g${attrs({ class: className ? `iso-solid ${className}` : "iso-solid", "data-lit": lit ? "" : undefined, "data-seamless": paths.seamless ? "" : undefined })}>${parts.join("")}</g>`;
}
function lineSvg(d, { tone = "lo", dotted = false, dashed = false, flow = false, className, free } = {}) {
    if (!d)
        return "";
    return `<path${attrs({
        class: className ? `iso-line ${className}` : "iso-line",
        "data-tone": tone,
        "data-free": free === true ? "" : free || undefined,
        "data-dotted": dotted ? "" : undefined,
        "data-dashed": dashed ? "" : undefined,
        "data-flow": flow ? "" : undefined,
        d,
    })}/>`;
}
function dotsSvg(points, { size = 0.5, tone = "mid", pulse = false } = {}) {
    const dots = points
        .map(([x, y, alpha], index) => `<circle cx="${tenth(x)}" cy="${tenth(y)}" r="${size}"${alpha !== undefined && alpha < 1 ? ` fill-opacity="${Math.max(0, alpha).toFixed(2)}"` : ""}${pulse ? ` data-pulse="" style="--pulse-at:${(index * 137) % 1600}ms"` : ""}/>`)
        .join("");
    return `<g class="iso-dots" data-tone="${tone}">${dots}</g>`;
}
function fadedSvg(list, style = {}) {
    const groups = new Map();
    for (const entry of list) {
        const [d, alpha] = Array.isArray(entry) ? entry : [entry.d, entry.alpha];
        if (!d || !(alpha > 0.02))
            continue;
        const level = Math.min(1, Math.round(alpha * 20) / 20);
        groups.set(level, (groups.get(level) ?? "") + d);
    }
    return [...groups].map(([alpha, d]) => (alpha >= 1 ? lineSvg(d, style) : `<g opacity="${alpha.toFixed(2)}">${lineSvg(d, style)}</g>`)).join("");
}
function fadeLineSvg(points, { fade = [0, 0], tone = "lo", className, stops = 6 } = {}) {
    if (points.length < 2)
        return "";
    const ease = (t) => t * t * (3 - 2 * t);
    const hashOf = (text) => {
        let hash = 2166136261;
        for (let index = 0; index < text.length; index++)
            hash = Math.imul(hash ^ text.charCodeAt(index), 16777619);
        return (hash >>> 0).toString(36);
    };
    const lengths = [0];
    for (let index = 1; index < points.length; index++)
        lengths.push(lengths[index - 1] + Math.hypot(points[index][0] - points[index - 1][0], points[index][1] - points[index - 1][1]));
    const at = (length) => {
        let index = 1;
        while (index < points.length - 1 && lengths[index] < length)
            index++;
        const span = lengths[index] - lengths[index - 1] || 1;
        const t = Math.max(0, Math.min(1, (length - lengths[index - 1]) / span));
        return [points[index - 1][0] + (points[index][0] - points[index - 1][0]) * t, points[index - 1][1] + (points[index][1] - points[index - 1][1]) * t];
    };
    const pieceOf = (from, to) => [at(from), ...points.filter((_, index) => lengths[index] > from + 1e-6 && lengths[index] < to - 1e-6), at(to)];
    const total = lengths[lengths.length - 1];
    if (total < 1e-6)
        return "";
    let [start, end] = Array.isArray(fade) ? fade : [fade, fade];
    if (start + end > total) {
        const share = total / (start + end);
        start *= share;
        end *= share;
    }
    const paint = `var(--anatomy-${tone})`;
    const ramp = (piece, rising) => {
        const d = pathOf(piece);
        const [x1, y1] = piece[0];
        const [x2, y2] = piece[piece.length - 1];
        const id = `iso-fade-${hashOf(`${d}|${tone}|${rising}`)}`;
        const marks = Array.from({ length: stops + 1 }, (_, index) => {
            const t = index / stops;
            const alpha = ease(rising ? t : 1 - t);
            return `<stop offset="${t.toFixed(3)}" stop-opacity="${alpha.toFixed(3)}" style="stop-color:${paint}"/>`;
        }).join("");
        const gradient = `<linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="${tenth(x1)}" y1="${tenth(y1)}" x2="${tenth(x2)}" y2="${tenth(y2)}">${marks}</linearGradient>`;
        return `<defs>${gradient}</defs><path${attrs({ class: className ? `iso-line ${className}` : "iso-line", "data-tone": tone, "data-free": rising ? "start" : "end", d, style: `stroke:url(#${id})` })}/>`;
    };
    const parts = [];
    if (start > 0.05)
        parts.push(ramp(pieceOf(0, start), true));
    if (total - end - start > 0.05)
        parts.push(lineSvg(pathOf(pieceOf(start, total - end)), { tone, className }));
    if (end > 0.05)
        parts.push(ramp(pieceOf(total - end, total), false));
    return `<g class="iso-fade">${parts.join("")}</g>`;
}
function wireSvg(from, to, { via = [], tone = "lo", dotted = false, dashed = false, flow = false, ends = "both", size = 1.2 } = {}) {
    const d = pathOf([from, ...via, to]);
    const end = ([x, y]) => `<circle class="iso-wire-end" cx="${tenth(x)}" cy="${tenth(y)}" r="${size}"/>`;
    return `<g class="iso-wire" data-tone="${tone}">${lineSvg(d, { tone, dotted, dashed, flow })}${ends === "both" || ends === "from" ? end(from) : ""}${ends === "both" || ends === "to" ? end(to) : ""}</g>`;
}
function faceTextSvg(transform, text, { size = 3, tone = "mid", anchor = "start" } = {}) {
    return `<text class="iso-face-text" data-tone="${tone}" transform="${transform}" font-size="${size}" text-anchor="${anchor}">${escape(text)}</text>`;
}
function groupSvg(children, extra = {}) {
    return `<g${attrs(extra)}>${Array.isArray(children) ? children.join("") : children}</g>`;
}
function figureSvg({ width, height, label, body, standalone = false, className }) {
    const style = standalone ? `<style>${ISO_CSS}</style>` : "";
    return `<svg${attrs({
        xmlns: "http://www.w3.org/2000/svg",
        class: `iso-svg${standalone ? " iso" : ""}${className ? ` ${className}` : ""}`,
        "data-theme": standalone || undefined,
        viewBox: `0 0 ${width} ${height}`,
        role: "img",
        "aria-label": label,
    })}>${style}${Array.isArray(body) ? body.join("") : body}</svg>`;
}
function swatchSvg(mark) {
    if (mark === "raised" || mark === "flat" || mark === "lit") {
        const body = mark === "flat" ? "M2 6.5 8 3.5 14 6.5 8 9.5Z" : "M2 4.5 8 1.5 14 4.5 14 6 8 9 2 6Z";
        const crease = mark === "flat" ? "" : `<path class="iso-swatch-crease" d="M2 4.5 8 7.5 14 4.5"/>`;
        return `<svg class="iso-swatch" data-mark="${mark}" viewBox="0 0 16 10" aria-hidden="true"><path d="${body}"/>${crease}</svg>`;
    }
    return `<svg class="iso-swatch" data-mark="${mark}" viewBox="0 0 16 10" aria-hidden="true"><path d="M1.5 5h13"/></svg>`;
}
function plateHtml({ fig, title, hint, readout = "", keys = [], caption, body }) {
    const corner = (name, text, extra = "") => `<span class="iso-plate-corner" data-corner="${name}"${extra}>${escape(text)}</span>`;
    const legend = keys.length || caption
        ? `<figcaption class="iso-legend">${keys.length ? `<span class="iso-keys">${keys.map((key) => `<span class="iso-key">${swatchSvg(key.mark)}${escape(key.label)}</span>`).join("")}</span>` : ""}${caption ? `<span class="iso-caption">${escape(caption)}</span>` : ""}</figcaption>`
        : "";
    return `<figure class="iso-figure"><div class="iso-plate"><div class="iso-plate-corners" aria-hidden="true">${corner("fig", fig)}${title ? corner("title", title) : ""}${hint ? corner("hint", hint) : ""}${corner("readout", readout, " data-readout")}</div>${body}</div>${legend}</figure>`;
}
function pageHtml({ title, theme = "dark", body, script = "", width = 650 }) {
    return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${escape(title)}</title><style>${ISO_CSS}${PAGE_CSS.replace("__WIDTH__", String(width))}</style></head><body class="iso" data-theme="${theme}"><main class="iso-page">${body}</main>${script ? `<script type="module">${script.replace(/<\/(script)/gi, "<\\/$1")}</script>` : ""}</body></html>`;
}
const PAGE_CSS = `
*{box-sizing:border-box}
html{color-scheme:dark}
body[data-theme="light"]{color-scheme:light}
body{margin:0;background:var(--anatomy-page);color:var(--anatomy-text);font:14px/1.6 ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;-webkit-font-smoothing:antialiased}
.iso-page{width:min(__WIDTH__px,100% - 32px);margin:64px auto 96px}
`;
const ISO_CSS = `
.iso{
  --anatomy-page:#0b0b0b;--anatomy-card:#131313;--anatomy-text:#a3a3a3;--anatomy-strong:#e6e6e6;--anatomy-muted:#6e6e6e;
  --anatomy-paper:#131313;--anatomy-face:#1b1b1b;--anatomy-top:#1c1c1c;
  --anatomy-shade-0:#0f0f0f;--anatomy-shade-1:#121212;--anatomy-shade-2:#151515;--anatomy-shade-3:#181818;
  --anatomy-lit-top:#262626;--anatomy-lit-shade:#1d1d1d;
  --anatomy-hi:#d4d4d4;--anatomy-mid:#6a6a6a;--anatomy-lo:#3e3e3e;--anatomy-faint:#2a2a2a;--anatomy-lit:#ffffff;
  --anatomy-halo:#050505;--anatomy-halo-opacity:.9;--anatomy-dot:#e6e6e6;
  --anatomy-red:#ff6b6b;--anatomy-green:#6be0a0;--anatomy-blue:#6b9bff;
  --anatomy-weight:.6px;--anatomy-ease:cubic-bezier(.32,.72,0,1);
  --anatomy-mono:ui-monospace,"SF Mono",Menlo,Consolas,monospace;
  --anatomy-lift:inset 0 1px 0 0 #ffffff0a,inset 0 0 0 1px #ffffff06,0 0 0 1px #00000026,0 1px 1px -.5px #00000014,0 3px 3px -1.5px #00000014,0 6px 6px -3px #00000014,0 12px 12px -6px #00000014;
}
.iso[data-theme="light"]{
  --anatomy-page:#f2f2ef;--anatomy-card:#fbfbfa;--anatomy-text:#57575a;--anatomy-strong:#18181a;--anatomy-muted:#8c8c90;
  --anatomy-paper:#fbfbfa;--anatomy-face:#ffffff;--anatomy-top:#ffffff;
  --anatomy-shade-0:#dcdcd9;--anatomy-shade-1:#e5e5e2;--anatomy-shade-2:#ededea;--anatomy-shade-3:#f4f4f1;
  --anatomy-lit-top:#ffffff;--anatomy-lit-shade:#eeeeeb;
  --anatomy-hi:#26262a;--anatomy-mid:#8a8a8f;--anatomy-lo:#b4b4b8;--anatomy-faint:#d4d4d6;--anatomy-lit:#000000;
  --anatomy-halo:#8a8a80;--anatomy-halo-opacity:.32;--anatomy-dot:#3a3a3e;
  --anatomy-red:#e5484d;--anatomy-green:#30a46c;--anatomy-blue:#3e63dd;
  --anatomy-lift:inset 0 1px 0 0 #ffffff,0 0 0 1px #0000000f,0 1px 1px -.5px #0000000a,0 3px 3px -1.5px #0000000a,0 6px 6px -3px #0000000a,0 12px 12px -6px #0000000a;
}
.iso-svg{display:block;width:100%;height:auto;overflow:visible}
.iso-svg path,.iso-svg circle{vector-effect:non-scaling-stroke}
.iso-fill{fill:var(--anatomy-paper);stroke:none}
.iso-solid[data-lit]>.iso-fill{fill:var(--anatomy-face)}
.iso-shade,.iso-top{stroke:none}
.iso-shade[data-shade="0"]{fill:var(--anatomy-shade-0)}
.iso-shade[data-shade="1"]{fill:var(--anatomy-shade-1)}
.iso-shade[data-shade="2"]{fill:var(--anatomy-shade-2)}
.iso-shade[data-shade="3"]{fill:var(--anatomy-shade-3)}
.iso-top{fill:var(--anatomy-top)}
.iso-solid[data-lit]>.iso-top{fill:var(--anatomy-lit-top)}
.iso-solid[data-lit]>.iso-shade{fill:var(--anatomy-lit-shade)}
.iso-solid[data-seamless]>.iso-shade,.iso-solid[data-seamless]>.iso-top{stroke-width:.4;stroke-linejoin:round}
.iso-solid[data-seamless]>.iso-shade[data-shade="0"]{stroke:var(--anatomy-shade-0)}
.iso-solid[data-seamless]>.iso-shade[data-shade="1"]{stroke:var(--anatomy-shade-1)}
.iso-solid[data-seamless]>.iso-shade[data-shade="2"]{stroke:var(--anatomy-shade-2)}
.iso-solid[data-seamless]>.iso-shade[data-shade="3"]{stroke:var(--anatomy-shade-3)}
.iso-solid[data-seamless]>.iso-top{stroke:var(--anatomy-top)}
.iso-solid[data-seamless][data-lit]>.iso-top{stroke:var(--anatomy-lit-top)}
.iso-solid[data-seamless][data-lit]>.iso-shade{stroke:var(--anatomy-lit-shade)}
.iso-solid[data-lit]>.iso-edge{stroke:var(--anatomy-lit)}
.iso-halo{fill:var(--anatomy-halo);stroke:none;filter:blur(9px);opacity:var(--anatomy-halo-opacity);transform:translateY(3px)}
.iso-line{fill:none;stroke:var(--anatomy-lo);stroke-width:var(--anatomy-weight);stroke-linecap:round;stroke-linejoin:round}
.iso-line[data-tone="hi"]{stroke:var(--anatomy-hi)}
.iso-line[data-tone="mid"]{stroke:var(--anatomy-mid)}
.iso-line[data-tone="lo"]{stroke:var(--anatomy-lo)}
.iso-line[data-tone="faint"]{stroke:var(--anatomy-faint)}
.iso-line[data-tone="lit"]{stroke:var(--anatomy-lit)}
.iso-line[data-tone="red"]{stroke:var(--anatomy-red)}
.iso-line[data-tone="green"]{stroke:var(--anatomy-green)}
.iso-line[data-tone="blue"]{stroke:var(--anatomy-blue)}
.iso-line[data-dotted]{stroke-dasharray:.01 3.5;stroke-width:1}
.iso-line[data-dashed]{stroke-dasharray:3 3}
.iso-line[data-flow]{stroke-dasharray:2 6}
.iso-wire-end{fill:var(--anatomy-paper);stroke:var(--anatomy-lo);stroke-width:var(--anatomy-weight)}
.iso-wire[data-tone="hi"] .iso-wire-end{stroke:var(--anatomy-hi)}
.iso-wire[data-tone="mid"] .iso-wire-end{stroke:var(--anatomy-mid)}
.iso-wire[data-tone="faint"] .iso-wire-end{stroke:var(--anatomy-faint)}
.iso-wire[data-tone="lit"] .iso-wire-end{stroke:var(--anatomy-lit)}
.iso-dots circle{fill:var(--anatomy-dot);stroke:none;opacity:.32}
.iso-dots[data-tone="hi"] circle{opacity:.85}
.iso-dots[data-tone="mid"] circle{opacity:.45}
.iso-dots[data-tone="lo"] circle{opacity:.22}
.iso-dots[data-tone="faint"] circle{opacity:.12}
.iso-face-text{fill:var(--anatomy-mid);font-family:var(--anatomy-mono);letter-spacing:.04em}
.iso-face-text[data-tone="hi"]{fill:var(--anatomy-hi)}
.iso-face-text[data-tone="lo"]{fill:var(--anatomy-lo)}
.iso-face-text[data-tone="faint"]{fill:var(--anatomy-faint)}
.tb-body{fill:var(--anatomy-shade-2);stroke:none}
.tb-shine{fill:var(--anatomy-top);stroke:none}
.tb-shade{fill:var(--anatomy-shade-0);stroke:none}
.tb-ring{fill:none;stroke:var(--anatomy-lo);stroke-width:.45;stroke-linecap:butt;stroke-linejoin:round}
.tb-ring[data-tone="mid"]{stroke:var(--anatomy-mid)}
.tb-ring[data-tone="faint"]{stroke:var(--anatomy-faint)}
.tb-ring[data-tone="hi"]{stroke:var(--anatomy-hi)}
@keyframes iso-flow{to{stroke-dashoffset:-32}}
@keyframes iso-pulse{0%,100%{opacity:.18}12%{opacity:1}40%{opacity:.18}}
.iso-line[data-flow]{animation:iso-flow 1600ms linear infinite}
.iso-dots circle[data-pulse]{animation:iso-pulse 1600ms steps(1,end) infinite;animation-delay:var(--pulse-at,0ms)}
.iso-figure{margin:32px 0 36px}
.iso-plate{position:relative;padding:52px 24px;border-radius:0;background:var(--anatomy-card);box-shadow:0 0 0 1px var(--anatomy-mid);--anatomy-paper:var(--anatomy-card)}
.iso-plate-corners{position:absolute;inset:18px 20px;pointer-events:none}
.iso-plate-corner{position:absolute;color:var(--anatomy-muted);font-family:var(--anatomy-mono);font-size:10.5px;line-height:1;letter-spacing:.04em;white-space:nowrap}
.iso-plate-corner[data-corner="fig"]{top:0;left:0;color:var(--anatomy-text)}
.iso-plate-corner[data-corner="title"]{top:0;right:0;text-transform:uppercase;letter-spacing:.1em}
.iso-plate-corner[data-corner="hint"]{bottom:0;left:0;text-transform:uppercase;letter-spacing:.1em}
.iso-plate-corner[data-corner="readout"]{right:0;bottom:0;color:var(--anatomy-text);font-variant-numeric:tabular-nums}
.iso-plate .iso-svg{margin:0 auto}
.iso-legend{display:grid;gap:8px;margin-top:12px;color:var(--anatomy-muted);font-size:13px;line-height:1.55}
.iso-keys{display:flex;flex-wrap:wrap;gap:6px 18px}
.iso-key{display:inline-flex;align-items:center;gap:7px}
.iso-swatch{width:16px;height:10px;flex:none;overflow:visible}
.iso-swatch path{fill:none;stroke:var(--anatomy-hi);stroke-width:1;vector-effect:non-scaling-stroke;stroke-linejoin:round;stroke-linecap:round}
.iso-swatch[data-mark="raised"] path,.iso-swatch[data-mark="flat"] path{stroke:var(--anatomy-mid)}
.iso-swatch[data-mark="lit"] path{stroke:var(--anatomy-lit)}
.iso-swatch[data-mark="dim"] path{stroke:var(--anatomy-lo)}
.iso-swatch[data-mark="dotted"] path{stroke-dasharray:.01 3;stroke-width:1.4}
.iso-swatch[data-mark="dashed"] path{stroke-dasharray:3 2.5}
.iso-swatch[data-mark="red"] path{stroke:var(--anatomy-red)}
.iso-swatch[data-mark="green"] path{stroke:var(--anatomy-green)}
.iso-swatch[data-mark="blue"] path{stroke:var(--anatomy-blue)}
.iso-swatch-crease{stroke:var(--anatomy-lo)!important}
@media (max-width:560px){.iso-plate{padding:48px 12px 70px}.iso-plate-corner[data-corner="hint"]{bottom:18px}}
@media (prefers-reduced-motion:reduce){.iso-line[data-flow],.iso-dots circle[data-pulse]{animation:none}}
`;

const cameras=[{"origin":[360,279.35617436857615],"scale":1.1709704399646517,"azimuth":61,"elevation":42},{"origin":[360,396.1722782708899],"scale":1.2125837279630642,"azimuth":65,"elevation":32},{"origin":[360,396.1722782708899],"scale":1.2125837279630642,"azimuth":65,"elevation":32},{"origin":[310,270],"scale":1.1,"azimuth":65,"elevation":18}];
{
const $=sel=>document.querySelector(sel), $$=sel=>[...document.querySelectorAll(sel)];
const data=[
 ['nerv / power + CAN','nerv tap','Two 2+2 connectors carry DC power and CAN along one branch. A local tap powers sensors and reports their data without adding an Ethernet cable.',[
 ['Power and CAN through','Two large contacts carry supply and return. Two smaller contacts carry CAN-H and CAN-L. Verify the exact connector variant and pinout before mating.',[-111,68,18],2.45],
 ['Branch controller','The microcontroller handles local sensing and telemetry. It is not a motor drive. The arm controller still owns the independent CAN branches.',[-21,4,4],2.6],
 ['Local ports','Two service headers and two SPI sensor ports. The drawing shows logical paths, not high-current routing or validated connector footprints.',[133,0,5],1.85],
 ['Logic supply','Convert the unregulated 36 to 60 V bus locally. Size each upstream segment for the sum of downstream loads, including transient and regenerative current.',[-109,-43,14],2.6]]],
 ['rana / feedback','Encoder','A 50 mm annular reader and a passive copper target. Stack them behind the motor, with the target fixed to the shaft and the reader fixed to the housing.',[
 ['Copper target','The outer track repeats 16 times per turn and the inner track repeats 15 times. The orange triangle marks the rotating reference.',[58,20,20],2.45,true],
 ['Excitation & pickups','The lower PCB carries excitation loops and patterned pickup coils. The copper sectors would change the coupled signal as they pass over the coils.',[-48,53,9],2.6],
 ['Absolute angle','In the ideal model, subtract the inner phase from the outer phase and wrap the result into 0° to 359°. At 30°, the phases are 120° and 90°: the difference is 30°.',[-25,-117,12],2.7],
 ['Bore & alignment','The inner pilot locates the rotating target. Offset, tilt and changes in the gap are the first errors to measure against a reference encoder.',[0,0,23],2.85,true]]],
 ['rana / 60 mm experiment','PCB motor','Keep the magnet rotor as a baseline. The copper version shown here has one stator. The simulation below tests a second board to suppress the opposing field.',[
 ['Printed stator','Each sector is one spiral winding. The nine coils would be grouped into three phases. Layer connections, losses and cooling still need a prototype.',[25,74,9],2.7],
 ['Rotor construction','Twelve discrete magnets alternate north and south around a PCB carrier. The marks show opposite polarities. The substrate locates the magnets; it is not itself magnetic.',[-26,73,24],2.6,true],
 ['Bearing & air gap','The hub centers the rotor. The gap is exaggerated here to expose the windings. Bearing runout and board flatness will set the practical clearance.',[0,0,32],2.8,true],
 ['Phase terminals','Three exposed copper lands connect the stator to an external three-phase drive. A cage rotor would require different control from the magnet rotor.',[120,0,10],3.1]]]
];
data.push(['rana / induction prototype','Copper stack','A 24-bar copper rotor turns between two black stator boards. Ferrite rings behind the boards give the field a return path.',[
 ['Stator pair','Nine coils per face. A 20° mechanical offset and a −60° electrical shift reinforce the three-pole-pair field and cancel the leading backward wave.',[19,80,75],2.45],
 ['Shorted rotor','Both end rings and all 24 bars share one 140 µm copper layer. The 0.24 mm rotor envelope includes 0.05 mm of support on each side. No magnets or contacts.',[12,64,0],2.5],
 ['Flux return','Each fixed ferrite ring sits on a 0.10 mm bond behind the stator. The CAD uses 1.50 mm rings. Compare with air in the drive study.',[18,48,128],2.4],
 ['Rotor clearance','Copper centers sit 1.20 mm apart. Subtract the rotor half-thickness (0.12 mm) and the distance to the first stator conductor center (0.08 mm) for 1.00 mm of free air per side.',[96,3,-27],2.25]]]);
const scene=$$('.scene'),links=$$('nav a'),canvas=scene.map(e=>e.querySelector('svg')),views=scene.map(e=>e.querySelector('.camera')),parts=$('#parts'),spinEls=scene.map(e=>e.querySelector('.spin')),readouts=scene.map(e=>e.querySelector('[data-readout]')),moving=scene.map(e=>[...e.querySelectorAll('[data-move="160"]')]);
const rings=$$('#view3 [data-name]'),offset={back:-114,bondB:-65,lower:-65,copper:0,upper:65,bondA:114,front:114};
const motion=matchMedia('(prefers-reduced-motion: reduce)'),themes=matchMedia('(prefers-color-scheme: dark)');
document.body.dataset.theme=themes.matches?'dark':'light';
$('#theme').onclick=()=>document.body.dataset.theme=document.body.dataset.theme==='light'?'dark':'light';
let idx=0,route=0,cage=false,focus=-1,zoom=1,tx=360,ty=270,current=[360,270,1],grab=null,active=true,now0=0,raf=0;
const motors=[null,{angle:30,apart:1,lift:1,play:!motion.matches},{angle:12,apart:1,lift:1,play:!motion.matches}];
motors.push({angle:0,apart:1,lift:1,play:!motion.matches});
const mod=n=>((n%360)+360)%360;
const pulses=[];
for(const p of $$('.route')){let copy=p.cloneNode();copy.classList.add('pulse');p.after(copy);pulses.push(copy)}
const layer=$('#view0 .route').parentNode;
const dots=[[-139,74],[-84,74],[0,8],[150,-57],[150,-19],[148,25],[148,66]].map(([x,y])=>{
 const node=document.createElementNS('http://www.w3.org/2000/svg','circle');
 node.setAttribute('class','node');node.setAttribute('cx',x);node.setAttribute('cy',y);node.setAttribute('r','4.2');node.style.display='none';layer.append(node);return node
});
$('#xray').onchange=()=>selectRoute(route);
canvas.forEach((el,i)=>{
 const thumb=el.cloneNode(true);thumb.setAttribute('aria-hidden','true');thumb.removeAttribute('aria-label');
 if(i){thumb.querySelector('.camera').setAttribute('transform','translate(360 270) scale(1.36) translate(-360 -380)')}
 if(i===3){
   thumb.querySelector('.camera').setAttribute('transform','translate(360 270) scale(1.64) translate(-310 -270)');
   thumb.querySelectorAll('.leader').forEach(el=>el.remove());
   thumb.querySelectorAll('[data-name]').forEach(e=>e.setAttribute('transform',translateAlong(cameras[3],[0,0,.52*offset[e.dataset.name]])));
 }
 thumb.querySelectorAll('.iso-halo,.pulse').forEach(p=>p.remove());links[i].prepend(thumb);
 el.setAttribute('tabindex','0');
 el.onkeydown=e=>{
 if(['ArrowLeft','ArrowRight',' ','Home','+','-','Escape'].includes(e.key)){
 e.preventDefault();
 if(e.key==='Home'||e.key==='Escape')return resetView();
 if(e.key==='+'||e.key==='-')return setZoom(zoom*(e.key==='+'?1.5:1/1.5));
 const dir=e.key==='ArrowLeft'?-1:1;
 if(!idx)return selectRoute((route+4+dir)%4);
 if(e.key===' ')return $('#play').click();
 turn(motors[idx].angle+dir*(e.shiftKey?15:1));}
 };
 el.onpointerdown=e=>{
 if(!idx&&zoom===1)return;
 el.setPointerCapture(e.pointerId);
 grab=[e.clientX,e.clientY,tx,ty,motors[idx]?.angle||0,720/el.clientWidth/zoom];
 if(idx)pause();
 };
 el.onpointermove=e=>{
 if(!grab)return;
 const [x,y,a,b,t,s]=grab;
 if(zoom>1){tx=a-(e.clientX-x)*s;ty=b-(e.clientY-y)*s;limit();current=[tx,ty,zoom];wake()}
 else turn(t+(e.clientX-x)*s*.55);
 };
 el.onpointerup=el.onpointercancel=el.onlostpointercapture=()=>grab=null;
});
const selected=(sel,n)=>$$(sel+' button').forEach((b,i)=>b.setAttribute('aria-pressed',String(n===i)));
function selectRoute(n){
 route=n;selected('#routes',route);
 const through=$('#xray').checked;
 scene[0].classList.toggle('transparent',through);
 dots.forEach((el,i)=>el.style.display=through&&[[0,1],[0,2,3],[0,2,4],[2,5,6]][n].includes(i)?'inline':'none');
 $$('#view0 .lamp,#view0 .route').forEach(e=>e.classList.toggle('on',e.classList.contains('route')?e.classList.contains('r'+route):[[],[0],[1],[2,3]][route].some(v=>e.classList.contains('r'+v))));
 let name=$$('#routes button')[n].textContent;
 readouts[0].textContent=['DC + CAN','CAN / TAP','DC / LOCAL','SPI / IN'][n];
 $('#pathtext').textContent=['The trunk passes straight through. Only the local electronics draw from the branch.','The local transceiver listens to the shared CAN pair. Terminate only the two ends of the bus.','The DC supply feeds the local converter, then logic and service power.','Both sensor ports report to the controller over short local connections.'][n];
}
function updatePlay(){
 const playing=motors[idx].play;
 const label=playing?'Pause rotation':'Play rotation';
 $('#play').title=label;$('#play').setAttribute('aria-label',label);
 $('#play').innerHTML='<svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor"><path d="'+(playing?'M3 2H6V14H3ZM10 2H13V14H10Z':'M4 1L14 8L4 15Z')+'"/></svg>';
}
function pause(){if(idx){motors[idx].play=false;updatePlay()}}
function turn(n){if(!idx)return;pause();motors[idx].angle=mod(n);wake()}
function configure(){
 scene[2].classList.toggle('induction',cage);
 selected('#variants',+cage);
 $('#rotorText').textContent=idx===1?'Subtract the inner phase from the outer and wrap at 360° to recover the joint angle. These are ideal values.':cage?'Experimental: 24 shorted copper bars, no magnets. Induction needs slip and its own drive strategy. Rotation here is illustrative.':'12 alternating magnet inserts in a PCB carrier. The animation shows motion only, not predicted torque or speed.';
 if(idx===2)parts.children[1].querySelector('p').textContent=cage?'Inner and outer rings join 24 radial conductors into closed paths. Test for measurable torque and heating before committing to this magnet-free design.':data[2][3][1][1];
 if(idx===3)$('#rotorText').innerHTML='<span id="dims">'+(scene[3].classList.contains('airOnly')?'Ø60 × 4.56 mm · air core':'Ø60 × 7.76 mm core · Ø14 mm bore')+'</span><br>Rotation is illustrative. <a href="#drive">Run the drive model ↓</a>';
 if(idx){selected('#arrange',1-motors[idx].apart);updatePlay()}
}
function limit(){
 const cx=360/zoom,cy=270/zoom;
 tx=Math.max(cx,Math.min(720-cx,tx));ty=Math.max(cy,Math.min(540-cy,ty));
}
function setZoom(z){
 zoom=Math.max(1,Math.min(4,z));if(zoom<1.01)zoom=1;
 limit();$('#fit').textContent=(Math.round(zoom*10)/10)+'×';$('#out').disabled=zoom===1;$('#in').disabled=zoom===4;
 $('.stage').classList.toggle('zoomed',zoom>1);
 scene[idx].querySelector('[data-corner=hint]').textContent=zoom>1?'Drag to pan':idx?'Drag to rotate':'Select a route';
 if(zoom===1){focus=-1;showFocus()}
 wake();
}
function showFocus(){
 [...parts.children].forEach((b,i)=>{
 b.setAttribute('aria-expanded',String(focus===i));b.querySelector('p').hidden=focus!==i;b.querySelector('.sign').textContent=focus===i?'−':'+';
 });
}
function resetView(){setZoom(1)}
function examine(i){
 if(focus===i)return resetView();
 focus=i;showFocus();pause();
 if(idx){motors[idx].apart=1;if(idx===1&&i===2)motors[idx].angle=30;configure()}
 const [,,pos,z,top]=data[idx][3][i];
 [tx,ty]=iso([pos[0],pos[1],pos[2]+(top?160:0)],cameras[idx]);setZoom(z)
}
function selectStudy(){
 idx=links.findIndex(el=>el.hash===location.hash);if(idx<0)idx=3;
 links.forEach((el,i)=>{if(i===idx)el.setAttribute('aria-current','page');else el.removeAttribute('aria-current');scene[i].hidden=i!==idx});
 const [cat,name,description,details]=data[idx];$('h1').textContent=name;$('#category').textContent=cat;$('#desc').textContent=description;
 $('#network').hidden=idx!==0;$('#machine').hidden=idx===0;$('#variants').hidden=idx!==2;$('#phase').hidden=idx!==1;
 parts.replaceChildren();
 details.forEach(([part,txt],i)=>{
 const b=document.createElement('button');b.innerHTML='<span class="part-id">0'+(i+1)+'</span><strong>'+part+'</strong><span class="sign">+</span><p hidden>'+txt+'</p>';
 b.onclick=()=>examine(i);parts.appendChild(b)
 });
 selectRoute(route);configure();current=[360,270,1];resetView();now0=0;
 if(raf)cancelAnimationFrame(raf);
 draw(performance.now(),true)
}
function wake(){if(!raf&&active&&!document.hidden)raf=requestAnimationFrame(draw)}
function draw(time,initial=false){
 raf=0;if(!initial&&(!active||document.hidden))return;
 const dt=now0?Math.min(50,time-now0):0;now0=time;
 const ease=(a,b)=>motion.matches||Math.abs(b-a)<.0002?b:a+(b-a)*(1-Math.exp(-dt/95));
 current=current.map((v,i)=>ease(v,[tx,ty,zoom][i]));
 let [cx,cy,z]=current,dy=0,loop=false;
 if(idx){
 const m=motors[idx];m.lift=ease(m.lift,m.apart);
 if(m.play)m.angle=mod(m.angle+dt*(idx===1?.009:.015));
 let a=mod(Math.round(m.angle));
 spinEls[idx].setAttribute('transform','rotate('+m.angle+')');
 const lift=translateAlong(cameras[idx],[0,0,m.lift*160]);
 for(const el of moving[idx])el.setAttribute('transform',lift);
 dy=(1-m.lift)*axisVector(cameras[idx],[0,0,80])[1];
 z*=1+(1-m.lift)*.31;
 if(idx===3){
   dy=0;cx-=50*(1-m.lift);z*=1+.16*(1-m.lift);
   rings.forEach(el=>el.setAttribute('transform',translateAlong(cameras[3],[0,0,m.lift*offset[el.dataset.name]])));
   scene[3].classList.toggle('noLeaders',m.lift<.91||zoom>1);
 }
 $('#angle').value=a;$('#deg').textContent=a+'°';
 readouts[idx].textContent=a+'° / '+(idx===1?'Ø50':'Ø60')+' MM';
 if(idx===1)$$('#phase b').forEach((b,i)=>b.textContent=mod([16,15,1][i]*a)+'°');
 loop=m.play||m.lift!==m.apart;
 }else if(!motion.matches){
 pulses.forEach(el=>el.setAttribute('stroke-dashoffset',(route===3?1:-1)*(time*.026%24)));loop=true
 }
 views[idx].setAttribute('transform','translate(360 270) scale('+z+') translate('+(-cx)+' '+(-cy+dy)+')');
 if(loop||current.some((v,i)=>v!==[tx,ty,zoom][i]))wake()
}
$$('#routes button').forEach((b,i)=>b.onclick=()=>selectRoute(i));
$$('#arrange button').forEach((b,i)=>b.onclick=()=>{resetView();motors[idx].apart=1-i;configure()});
$$('#variants button').forEach((b,i)=>b.onclick=()=>{
 cage=!!i;configure();
});
$('#play').onclick=()=>{motors[idx].play=!motors[idx].play;updatePlay();wake()};
$('#angle').oninput=e=>turn(+e.target.value);
$('#fit').onclick=resetView;
$('#in').onclick=()=>setZoom(zoom*1.5);
$('#out').onclick=()=>setZoom(zoom/1.5);
window.onhashchange=()=>{if(!['#simulation','#drive'].includes(location.hash))selectStudy()};
document.addEventListener('visibilitychange',()=>{now0=0;wake()});
motion.addEventListener('change',()=>{if(motion.matches){motors[1].play=motors[2].play=motors[3].play=false;pause()}wake()});
new IntersectionObserver(entries=>{active=entries.at(-1).isIntersecting;now0=0;wake()}).observe($('.stage'));
selectStudy();
}

const mag={
  "R": 3.773200536542168,
  "profiles": [
    {
      "mur": 1,
      "mm": 0,
      "L0": 9.14608416623054e-05,
      "L": 9.14608416623054e-05,
      "terms": [
        [
          3,
          2.050781258878365e-07,
          0.0015062707675547982,
          1.2252581361763182e-08
        ],
        [
          -15,
          -1.0769361857253541e-08,
          0.005536805280223261,
          2.5116914078923914e-08
        ],
        [
          21,
          -1.612812305362934e-09,
          0.0015062707675547985,
          1.2252581361763185e-08
        ],
        [
          -33,
          5.463587840672901e-10,
          0.005536805280223261,
          2.511691407892391e-08
        ],
        [
          39,
          3.649150799239866e-10,
          0.005536805280223262,
          2.511691407892391e-08
        ],
        [
          -51,
          -5.376766567998851e-12,
          0.0015062707675547954,
          1.2252581361763185e-08
        ],
        [
          57,
          -4.597667964075733e-11,
          0.0055368052802232575,
          2.5116914078923914e-08
        ],
        [
          -69,
          -4.509093016860265e-13,
          0.0015062707675548015,
          1.2252581361763182e-08
        ],
        [
          75,
          5.240121342094544e-12,
          0.0015062707675547985,
          1.2252581361763182e-08
        ],
        [
          -87,
          -1.6462073849601884e-13,
          0.005536805280223267,
          2.5116914078923914e-08
        ]
      ]
    },
    {
      "mur": 50,
      "mm": 1.5,
      "L0": 9.14608416623054e-05,
      "L": 0.0001930778364784993,
      "terms": [
        [
          3,
          4.905521718881467e-07,
          0.0015062707675547982,
          2.025950755819768e-08
        ],
        [
          -15,
          -1.4990919631258142e-08,
          0.005536805280223261,
          2.7996554054748884e-08
        ],
        [
          21,
          -1.9835199078045464e-09,
          0.0015062707675547985,
          2.0259507558197683e-08
        ],
        [
          -33,
          6.065552107444193e-10,
          0.005536805280223261,
          2.799655405474888e-08
        ],
        [
          39,
          3.9090007857376393e-10,
          0.005536805280223262,
          2.799655405474888e-08
        ],
        [
          -51,
          -5.661638184129893e-12,
          0.0015062707675547954,
          2.0259507558197683e-08
        ],
        [
          57,
          -4.7279925257401784e-11,
          0.0055368052802232575,
          2.7996554054748884e-08
        ],
        [
          -69,
          -4.661894514311238e-13,
          0.0015062707675548015,
          2.025950755819768e-08
        ],
        [
          75,
          5.293540487183215e-12,
          0.0015062707675547985,
          2.025950755819768e-08
        ],
        [
          -87,
          -1.6494779963098782e-13,
          0.005536805280223267,
          2.7996554054748884e-08
        ]
      ]
    },
    {
      "mur": 2200,
      "mm": 0.75,
      "L0": 9.14608416623054e-05,
      "L": 0.00021326947730258296,
      "terms": [
        [
          3,
          5.594448673701338e-07,
          0.0015062707675547982,
          2.2289302301486097e-08
        ],
        [
          -15,
          -1.52088313015748e-08,
          0.005536805280223261,
          2.819776114196414e-08
        ],
        [
          21,
          -1.9996402461165467e-09,
          0.0015062707675547985,
          2.2289302301486103e-08
        ],
        [
          -33,
          6.090006390878387e-10,
          0.005536805280223261,
          2.8197761141964137e-08
        ],
        [
          39,
          3.919436139713068e-10,
          0.005536805280223262,
          2.8197761141964137e-08
        ],
        [
          -51,
          -5.673032189463375e-12,
          0.0015062707675547954,
          2.2289302301486103e-08
        ],
        [
          57,
          -4.733191345442317e-11,
          0.0055368052802232575,
          2.819776114196414e-08
        ],
        [
          -69,
          -4.667986403536969e-13,
          0.0015062707675548015,
          2.2289302301486097e-08
        ],
        [
          75,
          5.295669074220482e-12,
          0.0015062707675547985,
          2.2289302301486097e-08
        ],
        [
          -87,
          -1.6496082028826857e-13,
          0.005536805280223267,
          2.819776114196414e-08
        ]
      ]
    },
    {
      "mur": 2200,
      "mm": 1.5,
      "L0": 9.14608416623054e-05,
      "L": 0.00021386426298661707,
      "terms": [
        [
          3,
          5.615570622626741e-07,
          0.0015062707675547982,
          2.2352595326916815e-08
        ],
        [
          -15,
          -1.521192921471594e-08,
          0.005536805280223261,
          2.8201587298887018e-08
        ],
        [
          21,
          -1.9997767371540895e-09,
          0.0015062707675547985,
          2.2352595326916818e-08
        ],
        [
          -33,
          6.090089549864836e-10,
          0.005536805280223261,
          2.8201587298887014e-08
        ],
        [
          39,
          3.9194549205309686e-10,
          0.005536805280223262,
          2.8201587298887014e-08
        ],
        [
          -51,
          -5.6730443623354604e-12,
          0.0015062707675547954,
          2.2352595326916818e-08
        ],
        [
          57,
          -4.7331924990647346e-11,
          0.0055368052802232575,
          2.8201587298887018e-08
        ],
        [
          -69,
          -4.667986150446606e-13,
          0.0015062707675548015,
          2.2352595326916815e-08
        ],
        [
          75,
          5.295668758360339e-12,
          0.0015062707675547985,
          2.2352595326916815e-08
        ],
        [
          -87,
          -1.6496081832913824e-13,
          0.005536805280223267,
          2.8201587298887018e-08
        ]
      ]
    },
    {
      "mur": 2200,
      "mm": 3,
      "L0": 9.14608416623054e-05,
      "L": 0.00021414995966010625,
      "terms": [
        [
          3,
          5.625822977320441e-07,
          0.0015062707675547982,
          2.2383411543031742e-08
        ],
        [
          -15,
          -1.521286743566187e-08,
          0.005536805280223261,
          2.8203067838393085e-08
        ],
        [
          21,
          -1.999803842657188e-09,
          0.0015062707675547985,
          2.2383411543031745e-08
        ],
        [
          -33,
          6.090098310489369e-10,
          0.005536805280223261,
          2.820306783839308e-08
        ],
        [
          39,
          3.919456233429626e-10,
          0.005536805280223262,
          2.820306783839308e-08
        ],
        [
          -51,
          -5.673044888815529e-12,
          0.0015062707675547954,
          2.2383411543031745e-08
        ],
        [
          57,
          -4.733192528624301e-11,
          0.0055368052802232575,
          2.8203067838393085e-08
        ],
        [
          -69,
          -4.667986144663702e-13,
          0.0015062707675548015,
          2.2383411543031742e-08
        ],
        [
          75,
          5.295668755739363e-12,
          0.0015062707675547985,
          2.2383411543031742e-08
        ],
        [
          -87,
          -1.649608183345075e-13,
          0.005536805280223267,
          2.8203067838393085e-08
        ]
      ]
    }
  ],
  "wide_M3": 5.618631022849856e-07,
  "infinite_M3": 5.618641755111875e-07
};
{
const id=s=>document.getElementById(s),controls=[...id('drive').querySelectorAll('select')],pi=Math.PI;
const torque=x=>x.toFixed(2)+' µN·m',fmt=x=>x.toFixed(2);
function solve(model,rpm,hz,bus,budget,drag){
 const shaft=rpm*pi/30,w=hz*2*pi;
 let x=w*model.L,r=2*mag.R,t=0,heat=0;
 for(const [n,M,R,L] of model.terms){
   const s=w-n*shaft,k=24*M*M/(R*R+(s*L)**2);
   t+=k*n*s*R;heat+=k*s*s*R;
   x-=w*k*s*s*L/3;r+=w*k*s*R/3;
 }
 const cap=.90*bus/Math.sqrt(6),ohm=Math.hypot(x,r);
 const I=Math.min(Math.sqrt(budget/(6*mag.R)),cap/ohm),sq=I*I,loss=6*mag.R*sq;
 const resist=drag+1e6*pi*1.85e-5*shaft*(.029**4-.007**4)/.001;
 const T=t*sq*1e6,net=T-resist;
 return {T,net,resist,I,loss,cap,phase:I*ohm,heat:heat*sq,input:3*r*sq,gross:shaft*t*sq,load:net*shaft/1000}
}
function recalc(){
 const [p,bus,f,cu,drag]=controls.map(e=>+e.value);
 const calc=(rpm,v=p)=>solve(mag.profiles[v],rpm,f*1000,bus,cu,drag);
 const st=calc(0),ref=calc(0,0),at=calc(1000);
 let step=2,secs=0;
 for(let j=0;j<1000;j+=step){
   if(calc(j).net<=0||calc(j+step).net<=0){secs=Infinity;break}
   secs+=step*5*pi/30/calc(j+step/2).net;
 }
 id('standstill').textContent=torque(st.T);
 id('rise').textContent=Number.isFinite(secs)?secs.toFixed(2)+' s':st.net<=0?'No start':'Below target';
 id('load').textContent=at.load>0?at.load.toFixed(2)+' mW':'None';
 id('outcome').textContent=(p?'The plates raise starting torque by a factor of '+fmt(st.T/ref.T)+' over the air core. ':'No plates: this is the voltage-limited air-core comparison. ')+(st.net<=0?'The selected drag prevents a start. ':at.net<=0?'The rotor starts but cannot maintain 1,000 rpm. ':'At 1,000 rpm, '+torque(at.T)+' gross leaves '+torque(at.net)+' after drag and air shear. ');
 id('inputW').textContent=at.input.toFixed(3)+' W';id('drawA').textContent=(1000*at.input/bus).toFixed(1)+' mA at '+bus+' V';
 id('useV').textContent=fmt(at.phase)+' V RMS';id('phaseA').textContent=at.I.toFixed(3)+' A RMS';
 id('statW').textContent=at.loss.toFixed(3)+' W';id('cageW').textContent=(at.heat*1000).toFixed(1)+' mW';id('grossW').textContent=(at.gross*1000).toFixed(2)+' mW';
 id('limitInfo').textContent='At 1,000 rpm'+(at.net<=0?' (externally driven)':'')+': '+fmt(at.cap)+' V RMS available per phase with 10% reserve. '+(at.loss<cu-1e-7?'Voltage limits the current before the selected copper loss is reached.':'The copper-loss budget limits current. More bus voltage will not raise torque at this setting.')+' Input excludes inverter and core losses.';
 const data=Array.from({length:101},(_,i)=>[calc(i*50),calc(i*50,0)]);
 const max=Math.ceil(1.12*Math.max(...data.flatMap(([v,b])=>[v.T,b.T,v.resist]))/4)*4;
 const X=j=>59+5.15*j,Y=t=>193-159*t/max;
 const label=(x,y,s,a='middle')=>'<text fill="currentColor" font-family="monospace" font-size="14" x="'+x+'" y="'+y+'" text-anchor="'+a+'">'+s+'</text>';
 const line=(get,col,width,dash='')=>'<path d="M'+data.map(([a,b],i)=>X(i)+' '+Y(get(a,b))).join('L')+'" fill="none" stroke="'+col+'" stroke-width="'+width+'" stroke-dasharray="'+dash+'"/>';
 let svg=label(10,20,'µN·m','start')+label(320,232,'Rotor speed (rpm)');
 for(let j=0;j<=4;j++)svg+='<path d="M59 '+Y(j*max/4)+'H574" stroke="var(--border)"/>'+label(47,Y(j*max/4)+4,j*max/4,'end');
 for(let j=0;j<=5;j++)svg+=label(X(j*20),212,j*1000);
 svg+='<path d="M'+X(20)+' 32V193" stroke="var(--muted)" opacity=".4"/>'+line(a=>a.resist,'var(--muted)',2,'6 5')+(p?line((a,b)=>b.T,'#439d97',2):'')+line(a=>a.T,'#ff6600',3)+'<circle cx="'+X(20)+'" cy="'+Y(at.T)+'" r="5" fill="#ff6600" stroke="var(--fg)"/>';
 id('response').innerHTML=svg;id('airKey').hidden=!p;
 id('view3').classList.toggle('airOnly',!p);
 if(id('dims'))id('dims').textContent=p?'Ø60 × 7.76 mm core · Ø14 mm bore':'Ø60 × 4.56 mm · air core';
 const compare=[2,3,4].map(i=>mag.profiles[i].mm+' mm: '+torque(calc(0,i).T));
 id('checks').textContent='Plate thickness sensitivity at these settings, μᵣ = 2200. '+compare.join(' · ')+'. At 4 kHz and 5 W, the fine-mesh air-core prediction at 1,000 rpm differs from the independent filament calculation by less than 0.1%. The enlarged-plate check gives '+(mag.wide_M3*1e6).toFixed(5)+' µH fundamental coupling, versus '+(mag.infinite_M3*1e6).toFixed(5)+' µH from the infinite-slab calculation. These checks test the numerics, not the physical motor.';
}
controls.forEach(e=>e.onchange=recalc);
id('resetStack').onclick=()=>{controls.forEach(e=>e.selectedIndex=[...e.options].findIndex(o=>o.defaultSelected));recalc()};
recalc();
}

{
 const root=document.querySelector('#simulation');
 const id=name=>document.getElementById(name);
 const inputs=[...root.querySelectorAll('select')];
 const lab=await fetch('./sweep.json').then(r=>r.json());
 function display(){
 const params=Object.fromEntries(inputs.map(e=>[e.id,+e.value]));
 const rows=lab.sweep.find(row=>Object.keys(params).every(name=>name==='drag'||name==='wind'||row[name]===params[name])).results;
 const drag=params.drag;
 const air=params.wind*1e6*params.faces*Math.PI/2*1.85e-5*(1000*Math.PI/30)*(.029**4-.007**4)/((params.gap-.2)*.001);
 const resist=k=>drag+air*k/10;
 const [t,p,h,i]=rows[10];
 const unit=v=>(Math.abs(v)<1?v.toFixed(3):v.toFixed(2))+' µN·m';
 id('startval').textContent=unit(rows[0][0]);id('runval').textContent=unit(t);
 let seconds=0;
 for(let n=0;n<10;n++){
 const u=rows[n][0]-resist(n),v=rows[n+1][0]-resist(n+1);
 if(Math.min(u,v)<=0){seconds=Infinity;break}
 seconds+=5*100*Math.PI/30*(Math.abs(u-v)<1e-10?1/u:Math.log(u/v)/(u-v));
 }
 const cross=rows.findIndex((r,k)=>r[0]<=resist(k));
 let limit=0;
 if(cross>0){
   const lo=rows[cross-1][0]-resist(cross-1), hi=rows[cross][0]-resist(cross);
   limit=Math.round(100*(cross-1+lo/(lo-hi)));
 }
 id('timeval').textContent=isFinite(seconds)?seconds.toFixed(1)+' s':rows[0][0]<=drag?'No start':'Below target';
 let y=rows.slice(0,21).map(r=>r[0]),min=Math.min(...y,0),max=Math.max(...y,resist(20),0),pad=(max-min)*.13;
 max+=pad;min-=pad;
 const Y=v=>183-152*(v-min)/(max-min),X=i=>64+25.35*i;
 let svg='';
 function label(x,y,t,anchor='middle'){return '<text x="'+x+'" y="'+y+'" font-size="13" font-family="monospace" text-anchor="'+anchor+'" fill="currentColor">'+t+'</text>'}
 for(let k=0;k<5;k++){
 const v=min+(max-min)*k/4;
 svg+='<path d="M64 '+Y(v)+'H571" stroke="var(--border)"/>'+label(53,Y(v)+4,v.toFixed((max-min)<2?2:1),'end')
 }
 for(let j=0;j<=20;j+=5)svg+=label(X(j),205,j*100);
 svg+=label(15,18,'µN·m','start')+label(317,224,'Rotor speed (rpm)')+
 '<path d="M64 '+Y(0)+'H571" stroke="var(--fg)" opacity=".35"/>'+
 '<path d="M64 '+Y(drag)+'L571 '+Y(resist(20))+'" stroke="var(--muted)" stroke-width="2" stroke-dasharray="6 5"/>'+
 '<path d="M'+y.map((v,k)=>X(k)+','+Y(v)).join(' L')+'" fill="none" stroke="#ff6600" stroke-width="3"/>'+
 '<circle cx="'+X(10)+'" cy="'+Y(t)+'" r="5" fill="#ff6600" stroke="var(--fg)"/>';
 id('curve').innerHTML=svg;
 id('finding').textContent=(limit?'Estimated no-load speed: '+limit.toLocaleString('en-US')+' rpm. ':'')+'At 1,000 rpm, air shear takes '+air.toFixed(2)+' µN·m and constant drag takes '+drag+' µN·m. '+(t<=resist(10)?'The rotor cannot sustain this speed.':'That leaves '+((t-resist(10))*Math.PI/30).toFixed(3)+' mW for a load.')+' Rotor heating at this speed is '+h.toFixed(1)+' mW on top of 5 W of stator copper loss ('+i.toFixed(3)+' A RMS per phase per board). With an assumed 0.20 T magnet field, the one-board PM reference gives '+(lab.pm/1000).toFixed(1)+' mN·m at the same stator loss.'
 }
 inputs.forEach(el=>el.onchange=display);
 id('restore').onclick=()=>{inputs.forEach(el=>el.selectedIndex=Math.max(0,[...el.options].findIndex(o=>o.defaultSelected)));display()};
 display();
}
