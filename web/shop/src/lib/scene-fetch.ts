// Loading the live 3D view: how far along it is, and a copy kept between visits.
//
// The viewer (public/viewer, vendored from vcad) fetches its wasm, a scene.json manifest and the scene's slabs with
// plain fetch(). This wraps fetch for /viewer/ and /scenes/ only, without forking the viewer:
//   - progress: bytes counted as they stream in, against the manifest's own wire sizes (plus the wasm's length);
//   - a copy: each slab is kept in Cache Storage under a key made of its path, the bake's source hashes and its wire
//     size, so a re-bake (same paths, new bytes) never pairs a new manifest with old slabs. Copies from an older bake
//     are dropped when the new manifest arrives. scene.json itself always comes from the network.
// A repeat visit then fetches only the manifest; decoding and the first render still take their time.

const CACHE = "muni-3d-v1";
const ours = (path: string) => path.startsWith("/viewer/") || path.startsWith("/scenes/");

interface Part {
  url: string;
  wire: number;
}
interface Manifest {
  source?: unknown;
  slabs?: Record<string, Part>;
  tools?: Record<string, Record<string, Part>>;
}

export interface Progress {
  /** bytes in so far (cached copies count whole, at once) */
  got: number;
  /** bytes expected so far; grows as the manifest and the wasm's length are learned */
  total: number;
}

let installed = false;
const listeners = new Set<(p: Progress) => void>();
const state: Progress = { got: 0, total: 0 };
/** the slabs the first view needs; tools fetched later are kept, but don't move the bar */
const counted = new Set<string>();
/** path -> cache key, from the manifest */
const keys = new Map<string, string>();

const emit = () => listeners.forEach((fn) => fn({ ...state }));

/** a short stable hash for the bake's source hashes */
const hash = (s: string) => {
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619);
  return (h >>> 0).toString(36);
};

/** the same response, with its body counted into the bar as it streams */
const counting = (res: Response, count: boolean) => {
  if (!count || !res.body) return res;
  const reader = res.body.getReader();
  const body = new ReadableStream<Uint8Array>({
    async pull(c) {
      const { done, value } = await reader.read();
      if (done) return c.close();
      state.got += value.byteLength;
      emit();
      c.enqueue(value);
    },
    cancel: (r) => reader.cancel(r),
  });
  return new Response(body, { status: res.status, statusText: res.statusText, headers: res.headers });
};

const learn = async (base: URL, m: Manifest) => {
  const v = hash(JSON.stringify(m.source ?? null));
  const add = (p: Part, count: boolean) => {
    const path = new URL(p.url, base).pathname;
    keys.set(path, `${path}?bake=${v}&wire=${p.wire}`);
    if (count && !counted.has(path)) {
      counted.add(path);
      state.total += p.wire;
    }
  };
  for (const p of Object.values(m.slabs ?? {})) add(p, true);
  for (const t of Object.values(m.tools ?? {})) for (const p of Object.values(t)) add(p, false);
  emit();
  // copies from another bake of this scene go
  if (!("caches" in globalThis)) return;
  const dir = new URL(".", base).pathname;
  const live = new Set(keys.values());
  const cache = await caches.open(CACHE);
  for (const req of await cache.keys()) {
    const u = new URL(req.url);
    if (u.pathname.startsWith(dir) && !live.has(u.pathname + u.search)) void cache.delete(req);
  }
};

/** Count and keep the 3D view's downloads. Call before the viewer loads; safe to call twice. */
export function watchSceneLoads(fn?: (p: Progress) => void) {
  if (fn) listeners.add(fn);
  if (installed) return () => fn && listeners.delete(fn);
  installed = true;
  const net = globalThis.fetch.bind(globalThis);
  globalThis.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = new URL(input instanceof Request ? input.url : String(input), location.href);
    if (url.origin !== location.origin || !ours(url.pathname)) return net(input, init);

    if (url.pathname.endsWith(".json")) {
      const res = await net(input, init);
      if (res.ok) await learn(url, (await res.clone().json().catch(() => ({}))) as Manifest).catch(() => {});
      return res;
    }

    const key = keys.get(url.pathname);
    const count = counted.has(url.pathname);
    const cache = key && "caches" in globalThis ? await caches.open(CACHE).catch(() => null) : null;
    const hit = cache ? await cache.match(new URL(key!, location.origin)) : undefined;
    if (hit) {
      if (count) (state.got += Number(new URL(key!, location.origin).searchParams.get("wire")) || 0), emit();
      return hit;
    }
    const res = await net(input, init);
    // the wasm (no manifest entry) joins the bar by its own length
    if (!key && url.pathname.endsWith(".wasm")) {
      const n = Number(res.headers.get("content-length"));
      if (n > 0) (state.total += n), emit();
      return counting(res, n > 0);
    }
    if (res.ok && cache) void cache.put(new URL(key!, location.origin), res.clone()).catch(() => {});
    return counting(res, count);
  };
  return () => fn && listeners.delete(fn);
}
