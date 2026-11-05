#!/usr/bin/env python3
"""Generate the OBS scene collection for the muni lab stream.

    python3 stream/obs/make_scenes.py > ~/Library/Application\\ Support/obs-studio/basic/scenes/muni-lab.json
    # or: OBS → Scene Collection → Import → stream/obs/muni-lab.json

Scene names match kino feed ids, so `kino live --obs` cuts between them.
Each scene carries the overlay as a browser source locked to that scene, so
a cut in OBS is also a cut in the graphics. Camera and screen sources are
created empty: pick the device / display once in OBS after importing.
"""

import argparse
import json
import os
import uuid

W, H = 1920, 1080  # overlay design size; scaled to the OBS canvas

# Must match the frames in overlay.html (.frame.screen / .frame.pip, inside the 1px border).
SCREEN = {"x": 0, "y": 0, "w": W, "h": H}
PIP = {"x": 1376, "y": 698, "w": 480, "h": 270}
# The robot's camera is 544x448; it sits in a window over the room at 1.5x.
EYES = {"x": 64, "y": 192, "w": 816, "h": 672}
# Every other scene keeps the robot's eyes in a small window (.frame.mini).
MINI = {"x": 64, "y": 192, "w": 480, "h": 395}

# kino feed id → what the scene shows (and which overlay layout)
SCENES = [
    ("cam-wide", "wide"),
    ("cam-close", "close"),
    ("cam-robot", "robot"),
    ("cam-g4", "g4"),
    ("screen-main", "screen"),
    ("starting", "starting"),
    ("brb", "brb"),
    ("end", "end"),
]

BOUNDS_SCALE_INNER = 2
BOUNDS_SCALE_OUTER = 1

# Security cameras burn a timestamp into the top and a name into the bottom;
# crop both and fill the frame (the fisheye edges are the cheapest to lose).
GARAGE_CROP = {"crop_top": 150, "crop_bottom": 160}
ALIGN_TOP_LEFT = 5


def uid():
    return str(uuid.uuid4())


def source(kind, name, settings, **extra):
    return {
        "id": kind,
        "versioned_id": kind,
        "name": name,
        "uuid": uid(),
        "settings": settings,
        "enabled": True,
        "muted": False,
        "volume": 1.0,
        "mixers": 255,
        "flags": 0,
        "sync": 0,
        "hotkeys": {},
        "filters": [],
        **extra,
    }


def item(src, idx, x=0, y=0, w=W, h=H, k=1.0, crop=None):
    x, y, w, h = x * k, y * k, w * k, h * k
    fill = crop is not None
    return {
        "name": src["name"],
        "source_uuid": src["uuid"],
        "id": idx,
        "visible": True,
        "locked": True,
        "rot": 0.0,
        "pos": {"x": float(x), "y": float(y)},
        "scale": {"x": 1.0, "y": 1.0},
        "align": ALIGN_TOP_LEFT,
        "bounds_type": BOUNDS_SCALE_OUTER if fill else BOUNDS_SCALE_INNER,
        "bounds_crop": fill,
        "bounds_align": 0,
        "bounds": {"x": float(w), "y": float(h)},
        "crop_left": 0, "crop_top": 0, "crop_right": 0, "crop_bottom": 0,
        **(crop or {}),
        "scale_filter": "disable",
        "blend_method": "default",
        "blend_type": "normal",
    }


def build(base_url, ws, canvas, garage, robot_uri, g4_uri):
    cw, ch = canvas
    k = cw / W
    # The room: a fixed wide camera over RTSP.
    cam = source("ffmpeg_source", "garage", {
        "is_local_file": False, "input": garage, "input_format": "rtsp",
        "ffmpeg_options": "rtsp_transport=tcp", "hw_decode": True,
        "reconnect_delay_sec": 2, "buffering_mb": 1,
        "restart_on_activate": False, "close_when_inactive": False,
    }, muted=True)  # its 16 kHz mic is worse than the phone's
    # The robot's own eyes, over RTSP.
    robot = source("ffmpeg_source", "robot eyes", {
        "is_local_file": False, "input": robot_uri, "input_format": "rtsp",
        "ffmpeg_options": "rtsp_transport=tcp", "hw_decode": True,
        "reconnect_delay_sec": 2, "buffering_mb": 1,
        "restart_on_activate": False, "close_when_inactive": False,
    }, muted=True)
    # A second room camera (UniFi G4 via Frigate's restream), another angle.
    g4 = source("ffmpeg_source", "g4", {
        "is_local_file": False, "input": g4_uri, "input_format": "rtsp",
        "ffmpeg_options": "rtsp_transport=tcp", "hw_decode": True,
        "reconnect_delay_sec": 2, "buffering_mb": 1,
        "restart_on_activate": False, "close_when_inactive": False,
    }, muted=True)
    # Close-up: the phone (Continuity Camera) or any webcam, picked in OBS after import.
    close = source("av_capture_input_v2", "close", {"use_preset": True, "preset": "AVCaptureSessionPresetHigh"},
                   muted=True)  # voice comes from `mic`; a second copy would echo
    # The same camera over the network: it pushes SRT to this Mac (caller,
    # srt://<mac>:9000). Layered over `close`, so USB shows when it's off.
    close_net = source("ffmpeg_source", "close (net)", {
        "input": "srt://0.0.0.0:9000?mode=listener&latency=120000", "input_format": "mpegts",
        "is_local_file": False, "hw_decode": True, "close_when_inactive": False,
        "restart_on_activate": False, "reconnect_delay_sec": 1, "buffering_mb": 1, "clear_on_media_end": True,
    }, muted=True)
    # System audio (music) sits around -28 dB average under the voice and
    # ducks ~8 dB more while you talk (compressor keyed off the mic); the
    # limiter catches spikes.
    screen = source("screen_capture", "screen", {"type": 0, "show_cursor": True}, volume=10 ** (-5 / 20), filters=[
        source("compressor_filter", "duck under voice", {"ratio": 10.0, "threshold": -36.0, "attack_time": 5,
                                                         "release_time": 400, "output_gain": 0.0, "sidechain_source": "mic"}),
        source("limiter_filter", "limiter", {"threshold": -6.0, "release_time": 60}),
        # Privacy: viewers see the screen 2.5 s late, and kino's privacy
        # worker reads `screen-raw` live: blocks over sensitive lines
        # (`privacy blocks`), this cover for the whole screen.
        # Saved enabled: covered until the worker vouches for it.
        # Down to the canvas first: the delay buffers ~36 frames, 2 GB at 5K.
        source("scale_filter", "scale to 4K", {"resolution": f"{cw}x{ch}", "sampling": "bilinear"}),
        source("gpu_delay", "delay", {"delay_ms": 2500}),
        source("color_filter_v2", "privacy", {"color_multiply": 0, "brightness": -1.0}),
    ])
    # The live, undelayed copy kino reads (privacy, screen changes). Never shown.
    screen_raw = source("screen_capture", "screen-raw", {"type": 0, "show_cursor": False}, muted=True)
    # A block over each sensitive line, layered right above every visible screen.
    blocks = source("browser_source", "privacy blocks", {
        "url": f"{base_url}/privacy.html" + (f"?feed={ws}" if ws else ""), "width": cw, "height": ch, "fps": 30,
        "reroute_audio": False, "shutdown": False, "restart_when_active": False,
    })
    # Voice: pick the microphone in OBS after import.
    # Chain: RNNoise for shop noise, +11 dB, 4:1 compression, limiter at -1 dB.
    mic = source("coreaudio_input_capture", "mic", {"device_id": "default"}, filters=[
        source("noise_suppress_filter_v2", "noise", {"method": "rnnoise"}),
        source("gain_filter", "gain", {"db": 11.0}),  # a phone at arm's length: speech median near -16 dB
        source("compressor_filter", "compressor", {"ratio": 4.0, "threshold": -20.0, "attack_time": 6, "release_time": 60, "output_gain": 4.0}),
        source("limiter_filter", "limiter", {"threshold": -1.0, "release_time": 60}),
    ])

    overlays = {}
    for scene in ("wide", "close", "robot", "screen", "starting", "brb", "end"):  # cam-g4 uses the wide layout
        url = f"{base_url}/overlay.html?scene={scene}" + (f"&ws={ws}" if ws else "") + (f"&scale={k:g}" if k != 1 else "")
        overlays[scene] = source("browser_source", f"overlay · {scene}", {
            "url": url, "width": cw, "height": ch, "fps": 30,
            "reroute_audio": False, "shutdown": False, "restart_when_active": False,
        })

    scenes = []
    for name, kind in SCENES:
        overlay = overlays["wide" if kind == "g4" else kind]
        items = []
        if kind == "wide":
            items.append(item(cam, 1, k=k, crop=GARAGE_CROP))
        elif kind == "close":
            # The close-up full frame, the screen in the PiP: what you're talking about.
            items += [item(close, 1, k=k, crop={}),
                      item(close_net, 2, k=k, crop={}),
                      item(screen, 3, PIP["x"], PIP["y"], PIP["w"], PIP["h"], k),
                      item(blocks, 4, PIP["x"], PIP["y"], PIP["w"], PIP["h"], k)]
        elif kind == "g4":
            items.append(item(g4, 1, k=k, crop={"crop_top": 40}))  # its burned-in clock
        elif kind == "robot":
            # What the robot sees, full frame; the room in the PiP.
            items += [item(robot, 1, k=k, crop={}),
                      item(cam, 2, PIP["x"], PIP["y"], PIP["w"], PIP["h"], k, GARAGE_CROP)]
        elif kind == "screen":
            # The screen full frame, you as a floating head in the PiP: someone
            # is always on screen. Walking away cuts to the wide anyway.
            items += [item(screen, 1, SCREEN["x"], SCREEN["y"], SCREEN["w"], SCREEN["h"], k),
                      item(blocks, 2, SCREEN["x"], SCREEN["y"], SCREEN["w"], SCREEN["h"], k),
                      item(close, 3, PIP["x"], PIP["y"], PIP["w"], PIP["h"], k, {}),
                      item(close_net, 4, PIP["x"], PIP["y"], PIP["w"], PIP["h"], k, {})]
        if kind in ("wide", "close", "screen", "g4"):
            items.append(item(robot, len(items) + 1, MINI["x"], MINI["y"], MINI["w"], MINI["h"], k))
        if kind not in ("screen", "close"):
            # OBS only refreshes a capture while it's in the live scene; park
            # the screen off-canvas so kino's screen worker sees it change
            # from any scene, not just the one showing it.
            items.append(item(screen, len(items) + 1, W * 4, 0, 160, 90, k))
        # The raw copy stays live everywhere so kino always reads the present.
        items.append(item(screen_raw, len(items) + 1, W * 4 + 200, 0, 160, 90, k))
        items.append(item(overlay, len(items) + 1, k=k))
        scenes.append(source("scene", name, {"items": items, "id_counter": len(items), "custom_size": False}))

    return {
        "name": "muni lab",
        "current_scene": "starting",
        "current_program_scene": "starting",
        "current_transition": "Fade",
        "transition_duration": 140,
        "transitions": [],
        "scene_order": [{"name": n} for n, _ in SCENES],
        "groups": [],
        "quick_transitions": [],
        "saved_projectors": [],
        "preview_locked": False,
        "scaling_enabled": False,
        "modules": {},
        "AuxAudioDevice1": mic,
        "sources": [cam, close, close_net, robot, g4, screen, screen_raw, blocks, *overlays.values(), *scenes],
    }


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--base-url", default="http://localhost:18765", help="where stream/ is served")
    ap.add_argument("--garage", default=os.environ.get("GARAGE_URI", "rtsp://camera.local:554/stream"), help="room camera RTSP url (or GARAGE_URI)")
    ap.add_argument("--robot", default=os.environ.get("ROBOT_URI", "rtsp://robot.local:554/eyes"), help="robot camera RTSP url (or ROBOT_URI)")
    ap.add_argument("--g4", default=os.environ.get("G4_URI", "rtsp://mew:8554/garage_g4_sub"), help="second room camera RTSP url (or G4_URI)")
    ap.add_argument("--canvas", default="1920x1080", help="OBS base canvas (Settings → Video), e.g. 3840x2160")
    ap.add_argument("--ws", default="ws://localhost:8766", help="kino overlay feed ('' to disable)")
    args = ap.parse_args()
    print(json.dumps(build(args.base_url.rstrip("/"), args.ws, tuple(map(int, args.canvas.lower().split("x"))), args.garage, args.robot, args.g4), indent=2))
