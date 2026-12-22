# Motion, video and sound

Covers anything that changes over time: UI motion, the logo animation, launch films, title cards, and UI and machine sound.

## Motion

- **One curve:** `cubic-bezier(0.2, 0, 0, 1)` (ease-out). There are no springs, no bounce and no ease-in-out, with one exception: the pilot light's breath.
- **Durations:** select 80 ms, overlay and toast 140 ms (plus a 4 px slide from the anchor), column 180 ms, workspace 220 ms. Exits are instant.
- **Never animate** readout values, text, faults, layout or orange outside selection. Page loads don't animate.
- **The breath:** 3.2 s, ease-in-out, shadow only. It is reserved for the live pilot light, on screen or in hardware. It is the only looping motion in the interface.
- **Faults never move.** An error light is steady.
- **Reduced motion** stops everything: every duration is 0, the breath holds at full, loaders stop. **OPEN** (O4): where a stopped loader's light rests. Placeholder: the middle.
- **Hero canvases** (Earthrise, the Dyson swarm) are allowed to move, as art. They stop under reduced motion.
- **OPEN** (O2): the vision post's drawings fade slowly (6 s for orange shapes in Part I; 5, 4 and 2.6 s elsewhere). They either keep that as artwork or stop. 6 s is not a second system timing.

v1 `tokens/motion.ts` (Tailwind easings, springs, 100–700 ms) is legacy.

## Video

Tooling is Remotion in `video/`.

| | spec |
|---|---|
| formats | 1920×1080 at 30 fps (landscape), 1080×1920 (vertical). Keep both cuts of a film in one project |
| safe area | title-safe 90 %, action-safe 95 %. Vertical keeps text out of the bottom 20 % (platform UI) |
| ground | `#0b0907` (not `#0a0a0a`) |
| type | Plex Sans 600 for titles, Plex Mono 500 for kickers and data, at the tracked caps +0.12em |
| title card | kicker in mono caps `label` → title in Plex Sans 600, 72 px, `text`. The subtitle is `label`, not orange |
| lower third | name in Plex Sans 600 + role in Plex Mono `label`, set on a hairline. No box, no gradient |
| the flame | one per frame: the logo dot, the product's accent or the cursor. Data overlays use `text` hairlines |
| cuts | hard cuts. Transitions use the one curve; no whip, zoom or glitch transitions except in product films with their own palette |
| end card | logo (flame on dark) + `muni.works`, held for 2 s |
| captions | burned-in for social, Plex Sans 500, `text` on a `scrim` bar |

- **Logo animation** (identity.md): the stroke draws on over 2.4 s, then the i-dot lands last. Use the one curve rather than ease-in-out and a spring (V1).
- **Product films** may use their product's palette. Yurei used vcad ghost cyan and red. The Muni end card and type stay.
- **Migrate:** `video/src/lib/brand.ts` sets both font stacks to Helvetica Neue and the ground to `#0a0a0a`. Point it at Plex and `#0b0907`. `TitleCard` uses an orange subtitle, which should be `label`.

## Sound

Output: `dist/sound.json`, synthesized with mote's synth (44.1 kHz mono, 6 parameters).

- **Character:** warm and mechanical, never startling. Only the e-stop is harsh.
- **Bands:** 100–300 Hz presence, 300–800 Hz communication, 800–2000 Hz alerts.
- **Machines speak; screens are quiet.** Screen UI sound is off by default and opt-in (G2). Robots have adaptive volume; consoles have fixed volume.
- **Escalation:** info → warning → danger → e-stop. Each step is higher and brighter.
- **Faults sound once and the light stays.** Sound never loops on a fault except the e-stop.

| sound | parameters | use |
|---|---|---|
| tick | 440 Hz, formant 1.8, +0.3 oct, 35 ms | selection (opt-in) |
| click | 600 Hz, 10 ms | press |
| toggle | 500 Hz, +0.8 oct, 18 ms | ■/□ |
| complete | 440 → 590 Hz, 140/180 ms | task done |
| notification | 580 Hz, formant 2.1, 200 ms | toast |
| yield | 520 → 390 Hz, 240 ms each | robot yields to a person |
| warning | 680 Hz × 3, 80 ms, 180 ms apart | needs attention |
| e-stop | 800 Hz, −0.5 oct, 900 ms | e-stop |
| sting | E4 · C4 · G3 (329.63 / 261.63 / 196 Hz) | the logo; the i-dot chord |

## Decisions

- **V1:** retime the logo animation to the one curve, or keep its spring as the brand's single bit of play?
