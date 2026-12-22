"""Studio product renders for the shop, in Blender, from the same baked scene the live 3D viewer shows.

One locked rig and camera rules for every product; two themes baked separately (light product
shots on the light page colour, dark on dark), each composited onto the exact page hex.

  blender -b -P render/studio.py -- <scene dir> <out dir> [--colorway black] [--tool knub]
                                    [--shots hero,front,side,top,detail] [--themes dark,light]
                                    [--samples 256] [--width 1800]

Rules (docs/plans/2026-12-17-product-images-design.md):
- One rig: key softbox, top softbox, two strip rims, a world fill in the theme colour (bounce).
  Only the theme changes the rig, never the product.
- Cameras by rule, not by eye: hero 3/4 (55 deg round, 18 deg up, 85 mm), flat views at 135 mm,
  a detail at 100 mm fitted to the tool end. The product fills 84% of the frame's limiting side.
- AgX, fixed exposure per theme. Floor is a shadow catcher; the film is transparent; the picture is
  laid over the page hex afterwards in sRGB, so the edge matches the page exactly.
- CAD edges get a bevel shader (0.6 mm) and a little roughness variation.
"""
import gzip
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

THEMES = {
    # page hex (sRGB), world fill strength, key, top, rim power (W), exposure
    "dark": {"bg": "#0b0907", "world": 0.6, "key": 45, "top": 22, "rim": 120, "exposure": 0.0},
    "light": {"bg": "#f3eee4", "world": 0.35, "key": 60, "top": 30, "rim": 50, "exposure": 0.0},
}
SHOTS = {
    # azimuth from the product's heading (deg), elevation (deg), lens (mm), what to fit.
    # The heading is where the product faces: for an arm, the base yaw (J1), so "side" is the reach profile.
    "hero": (-30, 18, 85, "all"),
    "front": (0, 4, 135, "all"),
    "side": (-90, 4, 135, "all"),
    "top": (-90, 89.5, 135, "all"),
    "detail": (-15, 22, 100, "tool"),
}
FILL = 0.84
MM = 0.001


def args():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    pos = [x for x in a if not x.startswith("--")]
    opt = {}
    for i, x in enumerate(a):
        if x.startswith("--") and i + 1 < len(a):
            opt[x[2:]] = a[i + 1]
    pos = [x for i, x in enumerate(a) if not x.startswith("--") and not (i > 0 and a[i - 1].startswith("--"))]
    return pos[0], pos[1], opt


def slab(path):
    b = gzip.open(path).read()
    st = 64
    n = len(b) // st
    a = np.frombuffer(b, np.uint8)
    o = np.empty_like(a)
    for k in range(st):
        o[k::st] = a[k * n : (k + 1) * n]
    f = o.view(np.float32).reshape(n, 16)
    u = o.view(np.uint32).reshape(n, 16)
    tri = f[:, [0, 1, 2, 4, 5, 6, 8, 9, 10]].reshape(n, 3, 3).astype(np.float64)
    return tri, u[:, 12].copy(), u[:, 13].copy()


def link_mats(m):
    """World transform of each link: rotate about its (absolute, zero-pose) origin by its joint value."""
    val = {j["name"]: j["value"] for j in m["joints"]}
    out = []
    for L in m["links"]:
        T = out[L["parent"]] if L["parent"] is not None else Matrix.Identity(4)
        if "joint" in L:
            o = Vector(L["origin"])
            R = Matrix.Rotation(math.radians(val.get(L["joint"], 0.0)), 4, Vector(L["axis"]))
            T = T @ Matrix.Translation(o) @ R @ Matrix.Translation(-o)
        out.append(T)
    return out


def hex_rgb(h):
    return [int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)]


def srgb_to_lin(c):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def material(name, row):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    r, g, b, metal, rough = row[:5]
    bsdf.inputs["Base Color"].default_value = (r, g, b, 1)
    bsdf.inputs["Metallic"].default_value = metal
    # roughness with a faint variation, so big faces don't read as CG-perfect
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 180.0
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["To Min"].default_value = max(0.0, rough - 0.04)
    mr.inputs["To Max"].default_value = min(1.0, rough + 0.04)
    nt.links.new(noise.outputs["Fac"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], bsdf.inputs["Roughness"])
    bev = nt.nodes.new("ShaderNodeBevel")
    bev.inputs["Radius"].default_value = 0.6 * MM
    bev.samples = 8
    nt.links.new(bev.outputs["Normal"], bsdf.inputs["Normal"])
    if name == "accent":  # the orange ring reads as a coloured part, not a light
        bsdf.inputs["Coat Weight"].default_value = 0.3
    return mat


def build(scene_dir, colorway, tool):
    m = json.load(open(os.path.join(scene_dir, "scene.json")))
    cw = m["colorways"][colorway]
    mats = [material(n, cw[i]) for i, n in enumerate(m["materials"])]
    T = link_mats(m)
    tri, mid, inst = slab(os.path.join(scene_dir, m["slabs"]["triangles"]["url"]))
    parts = []
    skip = {"desk"} | ({"bare"} if tool else set())
    for ii, I in enumerate(m["instances"]):
        if I["name"] in skip or I["name"].startswith("tool-"):
            continue
        sel = inst == ii
        if sel.any():
            parts.append((I["name"], tri[sel], mid[sel], T[I["link"]]))
    if tool:
        t = m["tools"][tool]
        ttri, tmid, _ = slab(os.path.join(scene_dir, t["triangles"]["url"]))
        parts.append(("tool-" + tool, ttri, tmid, T[m["mount"]["link"]]))
    allv = []
    tool_v = None
    for name, tr, mm_, M in parts:
        v = tr.reshape(-1, 3)
        R = np.array(M.to_3x3())
        t = np.array(M.translation)
        v = (v @ R.T + t) * MM
        allv.append(v)
        if name.startswith("tool-") or name == "wrist":
            tool_v = v if tool_v is None else np.vstack([tool_v, v])
        me = bpy.data.meshes.new(name)
        n = len(tr)
        me.from_pydata(v.tolist(), [], np.arange(n * 3).reshape(n, 3).tolist())
        used = sorted(set(mm_.tolist()))
        for k in used:
            me.materials.append(mats[k])
        idx = {k: i for i, k in enumerate(used)}
        me.polygons.foreach_set("material_index", [idx[k] for k in mm_.tolist()])
        ob = bpy.data.objects.new(name, me)
        bpy.context.collection.objects.link(ob)
        bpy.context.view_layer.objects.active = ob
        ob.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.remove_doubles(threshold=0.00002)
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode="OBJECT")
        bpy.ops.object.shade_auto_smooth(angle=math.radians(30))
        ob.select_set(False)
    return np.vstack(allv), tool_v


def rig(theme, allv):
    th = THEMES[theme]
    sc = bpy.context.scene
    lo, hi = allv.min(0), allv.max(0)
    c = (lo + hi) / 2
    size = float(np.linalg.norm(hi - lo))
    # world: the page colour, as the light the room bounces back
    w = bpy.data.worlds.new(theme)
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (*srgb_to_lin(hex_rgb(th["bg"])), 1)
    bg.inputs["Strength"].default_value = th["world"]
    sc.world = w
    # floor: shadow catcher at the base
    # the floor's shadow is faded out round the base afterwards (fade_floor), so it never shows an edge
    bpy.ops.mesh.primitive_plane_add(size=size * 8, location=(c[0], c[1], lo[2]))
    floor = bpy.context.object
    floor.is_shadow_catcher = True
    floor.name = "floor"

    def area(name, power, loc, sx, sy, color=(1, 1, 1)):
        d = bpy.data.lights.new(name, "AREA")
        d.shape = "RECTANGLE"
        d.size, d.size_y = sx, sy
        d.energy = power
        d.color = color
        ob = bpy.data.objects.new(name, d)
        sc.collection.objects.link(ob)
        ob.location = Vector(loc)
        dirn = Vector(c) - ob.location
        ob.rotation_euler = dirn.to_track_quat("-Z", "Y").to_euler()
        return ob

    # the rig is locked to the camera, the way a studio turns the product and not the lights:
    # (name, power, azimuth from the camera, elevation, distance x size, width, height, colour)
    rig_spec = [
        ("key", th["key"], 50, 38, 1.5, 1.4, 1.4, (1.0, 0.98, 0.95)),
        ("top", th["top"], 0, 88, 1.6, 1.8, 1.8, (1, 1, 1)),
        ("rim_l", th["rim"] * 0.7, 162, 18, 1.4, 0.12, 1.6, (1.0, 0.24, 0.0)),  # muni orange #ff6a00 kicker (Cam 2026-12-17)
        ("rim_r", th["rim"] * 0.8, -140, 16, 1.4, 0.18, 1.6, (0.95, 0.97, 1.0)),
    ]
    obs = {n: area(n, pw, (0, 0, 0), w_ * size, h_ * size, col) for n, pw, _, _, _, w_, h_, col in rig_spec}

    def place(cam_az):
        for n, _, daz, el, dist, *_ in rig_spec:
            az = math.radians(cam_az + daz)
            e = math.radians(el)
            ob = obs[n]
            ob.location = Vector(c) + dist * size * Vector((math.cos(e) * math.cos(az), math.cos(e) * math.sin(az), math.sin(e)))
            ob.rotation_euler = (Vector(c) - ob.location).to_track_quat("-Z", "Y").to_euler()

    sc["place_lights"] = 0  # marker; the function is returned
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.exposure = th["exposure"]
    return place


def viewer_camera(shot, mcam, width, heading):
    """The live viewer's camera (kosm-render), for side-by-side comparison: fixed target and distance,
    vertical fov, eye = target + d (cos el cos az, cos el sin az, sin el)."""
    az, el = SHOTS[shot][0] + heading, SHOTS[shot][1]
    sc = bpy.context.scene
    sc.render.resolution_x = width
    sc.render.resolution_y = round(width / mcam.get("aspect", 1.2))
    cd = bpy.data.cameras.new(shot)
    cd.sensor_fit = "VERTICAL"
    cd.angle_y = math.radians(mcam["fov"])
    cam = bpy.data.objects.new("cam-" + shot, cd)
    sc.collection.objects.link(cam)
    sc.camera = cam
    t = Vector(mcam["target"]) * MM
    d = mcam["distance"] * MM
    e, a = math.radians(el), math.radians(az)
    cam.location = t + d * Vector((math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)))
    cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
    cd.clip_start, cd.clip_end = d * 0.05, d * 20
    R = np.array(cam.rotation_euler.to_matrix())
    th = math.tan(cd.angle_y / 2)
    asp = sc.render.resolution_x / sc.render.resolution_y
    return {"loc": np.array(cam.location), "R": R, "half_w": th * asp, "half_h": th, "shift": (0.0, 0.0)}


def camera(shot, allv, tool_v, width, heading=0.0):
    az, el, lens, fit = SHOTS[shot]
    az += heading
    pts = allv if fit == "all" else tool_v
    sc = bpy.context.scene
    sc.render.resolution_x = width
    sc.render.resolution_y = round(width * 5 / 6)
    cam_d = bpy.data.cameras.new(shot)
    cam_d.lens = lens
    cam_d.sensor_fit = "HORIZONTAL"
    cam_d.sensor_width = 36
    cam = bpy.data.objects.new("cam-" + shot, cam_d)
    sc.collection.objects.link(cam)
    sc.camera = cam
    lo, hi = pts.min(0), pts.max(0)
    c = Vector(((lo + hi) / 2).tolist())
    d = Vector((math.cos(math.radians(el)) * math.cos(math.radians(az)),
                math.cos(math.radians(el)) * math.sin(math.radians(az)),
                math.sin(math.radians(el))))
    up = Vector((0, 0, 1)) if el < 80 else Vector((1, 0, 0))
    rot = (-d).to_track_quat("-Z", "Y")
    if el >= 80:
        rot = Matrix(((0, -1, 0), (1, 0, 0), (0, 0, 1))).to_quaternion()
    cam.rotation_euler = rot.to_euler()
    R = np.array(rot.to_matrix())  # camera axes in world: columns x, y, z
    sub = pts[:: max(1, len(pts) // 20000)]
    half_w = 18.0 / lens
    half_h = half_w * 5 / 6

    def spans(dist):
        p = (sub - (np.array(c) + np.array(d) * dist)) @ R  # camera space
        z = -p[:, 2]
        x, y = p[:, 0] / z, p[:, 1] / z
        return x, y

    # distance so the product fills FILL of the limiting side; then recentre on the projected box
    dist = float(np.linalg.norm(hi - lo)) * 3
    for _ in range(40):
        x, y = spans(dist)
        f = max((x.max() - x.min()) / (2 * half_w), (y.max() - y.min()) / (2 * half_h))
        dist *= f / FILL
    cam.location = c + d * dist
    x, y = spans(dist)
    cam_d.shift_x = (x.max() + x.min()) / 2 / (2 * half_w)
    cam_d.shift_y = (y.max() + y.min()) / 2 / (2 * half_w)
    cam_d.clip_start = dist * 0.05
    cam_d.clip_end = dist * 20
    return {"loc": np.array(cam.location), "R": R, "half_w": half_w, "half_h": half_h,
            "shift": (cam_d.shift_x, cam_d.shift_y)}


def setup_render(samples):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    try:
        prefs.compute_device_type = "METAL"
        prefs.get_devices()
        for dv in prefs.devices:
            dv.use = True
        sc.cycles.device = "GPU"
    except TypeError:
        pass
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 8
    sc.cycles.sample_clamp_indirect = 8
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.image_settings.color_depth = "16"


def fade_floor(cam, w, h, floor_z, centre, r0, r1):
    """Per pixel: how much of the floor's shadow to keep, by where the pixel's ray meets the floor."""
    i = (np.arange(w) + 0.5) / w - 0.5
    j = (np.arange(h) + 0.5) / h - 0.5
    X = (i[None, :] + cam["shift"][0]) * 2 * cam["half_w"]
    Y = j[:, None] * 2 * cam["half_h"] + cam["shift"][1] * 2 * cam["half_w"]
    dirs = np.stack(np.broadcast_arrays(X, Y, -np.ones_like(X)), -1) @ cam["R"].T
    t = (floor_z - cam["loc"][2]) / np.where(np.abs(dirs[..., 2]) < 1e-9, -1e-9, dirs[..., 2])
    hit = cam["loc"][None, None, :2] + dirs[..., :2] * t[..., None]
    r = np.linalg.norm(hit - centre[None, None, :], axis=-1)
    k = np.clip((r - r0) / (r1 - r0), 0, 1)
    keep = 1 - k * k * (3 - 2 * k)
    return np.where(t > 0, keep, 0.0)[..., None].astype(np.float32)


def load_px(png):
    im = bpy.data.images.load(png)
    w, h = im.size
    px = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(im)
    return px, w, h


def flatten(png, out_webp, hexbg, obj_png=None, keep=None):
    """Lay the render over the page colour in sRGB, as the browser would, and save WebP.
    With the object-only alpha and a keep map, the floor's shadow fades out round the base."""
    px, w, h = load_px(png)
    a = px[..., 3:4]
    if obj_png is not None:
        ao = load_px(obj_png)[0][..., 3:4]
        shadow = np.clip((a - ao) / np.maximum(1 - ao, 1e-4), 0, 1)
        a2 = ao + (1 - ao) * shadow * keep
        px[..., :3] *= np.where(a > 1e-4, 1.0, 0.0)  # colour stays straight; only the coverage changes
        a = a2
    bgc = np.array(hex_rgb(hexbg), dtype=np.float32)
    # images loaded from PNG are linear in Blender's buffer; go back to sRGB for the over
    lin = px[..., :3]
    srgb = np.where(lin <= 0.0031308, lin * 12.92, 1.055 * np.power(np.clip(lin, 0, None), 1 / 2.4) - 0.055)
    # straight alpha in the file: colour is unpremultiplied
    outc = srgb * a + bgc * (1 - a)
    lin_out = np.where(outc <= 0.04045, outc / 12.92, np.power((outc + 0.055) / 1.055, 2.4))
    o = bpy.data.images.new(os.path.basename(out_webp), w, h, alpha=False)
    o.pixels[:] = np.concatenate([lin_out, np.ones_like(a)], axis=2).ravel().tolist()
    o.filepath_raw = out_webp
    o.file_format = "WEBP"
    sc = bpy.context.scene
    sc.render.image_settings.file_format = "WEBP"
    sc.render.image_settings.color_mode = "RGB"
    sc.render.image_settings.quality = 88
    o.save_render(out_webp, scene=sc)
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    # back to 16-bit: an 8-bit PNG loads gamma-encoded, and every later shot would be encoded twice
    sc.render.image_settings.color_depth = "16"


def main():
    scene_dir, out_dir, opt = args()
    os.makedirs(out_dir, exist_ok=True)
    shots = opt.get("shots", "hero,front,side,top,detail").split(",")
    themes = opt.get("themes", "dark,light").split(",")
    width = int(opt.get("width", 1800))
    for theme in themes:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        setup_render(int(opt.get("samples", 256)))
        allv, tool_v = build(scene_dir, opt.get("colorway", "black"), opt.get("tool", "knub") or None)
        m = json.load(open(os.path.join(scene_dir, "scene.json")))
        heading = next((j["value"] for j in m.get("joints", []) if j["name"].startswith("J1")), 0.0)
        place = rig(theme, allv)
        sc = bpy.context.scene
        floor = bpy.data.objects["floor"]
        size = float(np.linalg.norm(allv.max(0) - allv.min(0)))
        base = allv[allv[:, 2] < allv[:, 2].min() + 0.01]
        centre = (base.min(0)[:2] + base.max(0)[:2]) / 2
        samples = sc.cycles.samples
        for shot in shots:
            if opt.get("match") == "viewer":
                cam = viewer_camera(shot, m["camera"], width, heading)
            else:
                cam = camera(shot, allv, tool_v, width, heading)
            place(SHOTS[shot][0] + heading)
            png = os.path.join(out_dir, f"{shot}-{theme}.png")
            sc.render.filepath = png
            bpy.ops.render.render(write_still=True)
            # the object alone, cheaply, to tell its coverage from the floor's shadow
            obj = os.path.join(out_dir, f".{shot}-{theme}-obj.png")
            floor.hide_render, sc.cycles.samples, sc.cycles.use_denoising = True, 16, False
            sc.render.filepath = obj
            bpy.ops.render.render(write_still=True)
            floor.hide_render, sc.cycles.samples, sc.cycles.use_denoising = False, samples, True
            keep = fade_floor(cam, sc.render.resolution_x, sc.render.resolution_y, float(allv[:, 2].min()),
                              centre, 0.18 * size, 0.6 * size)
            flatten(png, os.path.join(out_dir, f"{shot}-{theme}.webp"), THEMES[theme]["bg"], obj, keep)
            os.remove(obj)
            print("RENDERED", shot, theme, flush=True)


main()
