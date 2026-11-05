# stream

Broadcast graphics for streaming lab work, in Pilot Light. Sized for phones: most viewers watch a 1080p stream ~390pt wide, so no readable text is under 28px. OBS owns the video; these are browser sources.

```
wide cam ─┐
screen ───┼─► OBS ─► stream + local recordings
overlay ──┘    ▲
kino ──────────┘ cuts scenes, and feeds the overlay markers over ws
```

## Run

```bash
python3 -m http.server 18765 -d stream          # serve the overlay
GARAGE_URI=rtsp://... python3 stream/obs/make_scenes.py --canvas 3840x2160 > stream/obs/muni-lab.json   # match Settings → Video → base canvas
```

OBS → Scene Collection → Import → `stream/obs/muni-lab.json`, then pick the display in `screen` and the microphone in `mic`. The room camera comes from `GARAGE_URI` (RTSP); its burned-in timestamp and label are cropped off. Add `http://localhost:18765/control.html` as a custom browser dock for the task list, title and notes.

Scenes are named after kino feed ids (`cam-wide`, `screen-main`) plus `starting`, `brb`, `end`. Each carries the overlay locked to that scene with `?scene=`, so an OBS cut is a graphics cut.

```bash
GARAGE_URI=rtsp://... MIC=iphone stream/live.sh   # serve overlay + kino live --obs, watching this repo
stream/live.sh ~/Developer/rose      # or watch these repos instead
```

Graphics and cuts run themselves. kino gets three inputs from `live.sh`:

- **git** (`kino worker git --branches`): "Now" is `TASK` (default "Ascending the Kardashev scale"). Your commits on any branch or worktree of every public `ORG` repo (default `muni-works`) checked out under `~/Developer` become notes; private repos are left out. Pass repo paths to `live.sh` to watch those instead.
- **garage motion** (`kino worker room`, `GARAGE_URI_SUB` or `GARAGE_URI`): moving around the room favours the wide; sitting at the desk lets the screen win. No motion yet shows "starting"; 3 min without motion shows "be right back"; motion brings back the wide.
- **screen changes** (`kino worker screen`): thumbnails of the OBS `screen` source twice a second; a busy screen cuts to `screen-main`.
- **talking** (`kino worker speaker`, mic by name in `MIC`): speech cuts to `cam-close`, the close-up camera (`close` source; the phone or any webcam).
- **robot** (`kino worker room --no-cards` on `ROBOT_URI`, optional): motion in the robot's own camera cuts to `cam-robot`, the room with the robot's view in a window.
- **robot state** (`kino worker robot`, `ROBOT_FORNIX=host:port`, optional): reads an ipse body's fornix feed (read-only, never sends) and shows its mode, who holds the motors, battery, SoC temperature and faults in the top-right panel.
- **music** (`kino worker music`): the Music app's current track shows as "Playing" in the top-right panel and the ticker. It never starts Music. Music's audio reaches the stream through the screen source, ducked under your voice; mind the platform's copyright rules.

The screen source is parked off-canvas in every scene so OBS keeps it updating. The desk zone is `--desk 0.27,0.10,0.48,0.55` on the garage frame. With the garage door open the camera is blind, so kino stays on "starting". The control dock is optional, for titles or a step list.

## Control dock

`stream/serve.sh install` keeps `kino serve` running at login (a LaunchAgent; `uninstall` removes it, or run `stream/serve.sh` in a terminal instead). It serves the overlay on 18765 and lets the dock start and stop the stream: **Start** runs `live.sh` with the settings in `~/.config/kino/live.env` (camera URLs, `MIC`, `TASK`); **Stop** takes two presses and runs `live.sh`'s normal shutdown (screen covered, recordings stopped, chapters written).

`http://localhost:18765/kino.html` as an OBS custom browser dock (Docks → Custom Browser Docks): kino's own controls, over its feed (8766) and control socket (8767).

- **Privacy**: whether the screen is covered, and a hold (button or `H`) that keeps it covered until you lift it, whatever the guard sees. The hold is a file (`$TMPDIR/kino-privacy-hold`), so it survives kino restarts.
- **Director**: auto, or pin one scene (wide, close, robot, screen) until you press auto.
- **Cards**: starting, be right back, end.
- **Now**: the task line on the overlay.

Each press is logged as a marker (`card: screen-main`, `privacy: hold on`, `now: …`). The control socket only listens on localhost: anyone who can reach it can cut the stream and lift a hold. The older `control.html` (titles, step list, ticker) still works alongside it.

## Recording and chapters

Footage lives on the store (`STORE`, default `mew:/mnt/data/cam/muni-lab`), one folder per stream:

- `garage-N.mkv`, `robot-N.mkv`: untouched copies of the camera streams, recorded by ffmpeg on mew itself (the streams are served from there, so no Mac disk or network). A new part starts whenever a camera drops and returns.
- OBS's program recording plus clean `screen` and `close` files (Source Record, record-while-streaming; the screen goes through the hidden `iso · screen` scene because the plugin skips screen captures directly). These record on the Mac and move to mew when `live.sh` stops.
- `events.jsonl` (kino's log) and `chapters.txt` (YouTube chapters).

`stream/offload.sh [session]` moves anything still on the Mac; files OBS is still writing wait for the next run. Start the stream before `live.sh` so chapters line up with the VOD; otherwise `kino chapters events.jsonl --offset <seconds>`.

## Privacy

The screen viewers see runs 2.5 s behind (`delay` filter on `screen`); kino's privacy worker reads `screen-raw`, an undelayed copy parked off-canvas, and acts before anything sensitive reaches the output:

- on-device text recognition (Apple Vision, at two scales since each drops different short lines) of every frame, matched against emails, IP and MAC addresses, API keys and tokens (provider formats, `*_KEY=` env lines, bearer headers, passwords in URLs, webhook URLs, SSH keys), one-time codes, card numbers (Luhn-checked), SSNs, phone numbers, street addresses, units, ZIPs, PO boxes, GPS coordinates and your own words in `~/.config/kino/private-words` (kept off the repo). Hostnames are fine. Each hit gets a block over just that line, labelled with what it is (`email`, `secret`…), drawn by `privacy.html` (the `privacy blocks` source, right above the screen wherever it shows); it lifts 2.8 s after the line is gone. The dock lists what's blocked, so you can move it;
- sensitive apps in front (Messages, Mail, 1Password, Slack, System Settings…) and the lock screen cover the whole screen while they're there, and the cover says why.

`kino worker privacy --check shot.png` prints what a screenshot would cover (the matched text itself, so not on stream).

It fails closed: the cover is saved on, a watchdog covers the whole screen if detection stalls, and errors and exits cover. The blocks need the overlay feed: keep `privacy blocks` in the scene. Outside `live.sh` the screen therefore stays black in OBS. The whole-screen cover sits on the source, so every scene, PiP and the screen recording are scrubbed alike. `privacy:` markers go in the log (category only) for trimming VODs.

## Overlay

- `overlay.html?scene=wide|screen|starting|brb|end`: lock the layout. Unlocked, it follows the control panel and kino's cuts.
- `?ws=ws://localhost:8766`: kino feed. Marker labels `"<commit|pass|fail|build|note>: <text> | <detail>"` become notes.
- `?demo=1`, `?demo=cycle`: sample content.

Screen scene: the screen fills the canvas like the wide; you sit in a PiP from the `close` camera, 480×270 at (1376,698). Close-up scene: the close camera full frame with the screen in the same PiP. `make_scenes.py` places sources there; change both together.

Preview without OBS: open `overlay.html?ws=ws://127.0.0.1:8766` and run `kino --overlay 127.0.0.1:8766 --realtime replay examples/lab-session.jsonl`.

## Audio

Voice comes from one microphone with RNNoise, +11 dB gain, a 4:1 compressor and a -1 dB limiter. Screen (system) audio, mostly music, is set to -5 dB (about -28 dB average), ducks ~8 dB while you talk (compressor sidechained to `mic`) and is limited at -6 dB. The `close` camera's audio is muted so the voice isn't doubled. The garage camera's audio is muted: 16 kHz and across the room.
