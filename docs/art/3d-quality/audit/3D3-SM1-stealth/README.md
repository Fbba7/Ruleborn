# 3D3-SM1-stealth — proof pictures

Stealth on the heist screen (Q7): the shown guard's three zones from
`zones()`, cover marks from `cover()` inside them, and one marker per guard
with its meter, state icon and heard pointer. Every picture comes from a real
rehearsal on WorldTests' island. Nothing is staged: every state shown is one
the simulation reached, and the screen reads it and never works it out.

The pictures are 540 px wide JPEGs, scaled down from the 1080×2340 renders.

## Before and after (the audit tool's four heist pictures)

| Picture | Before (6e09a943) | After (round 3) |
|---|---|---|
| Play zoom | `before_heist_play.jpg` | `after_heist_play.jpg` |
| Close | `before_heist_close.jpg` | `after_heist_close.jpg` |
| World | `before_heist_world.jpg` | `after_heist_world.jpg` |
| Dusk | `before_heist_dusk.jpg` | `after_heist_dusk.jpg` |

`python3 tools/render/audit.py OUT --only heist_play,heist_world,heist_close,heist_dusk`.
The slice's gains hold:

- **Q1:** heist_play's clear band is 55.64% before and after (at least 55%).
- **Q4 and Q11:** unchanged. Every head and marker is clear, apart from `guard g0`
  in heist_close, which was already off-frame before this task.
- **Q6:** one marker per guard, enforced by check 379.

## Hiding places and D23

The state, zone and before-and-after pictures below were rendered while the
screen still marked hiding places from `cover()` bits 2 and 3, the feature
alone, so the pale rings sit on every tall grass tile inside a shown zone.
Decision D23 (plan section 12) moved that to bit 4, "hides now", which
3D3-DT1-cover added to the simulation (merged at b4cdf494). The screen reads
bit 4 only (check 373); the unlit dots, the zones, markers and heard rings
are unchanged.

Re-rendered from bit 4, on main with 3D3-DT1-cover:

- `zones_hide_bit4.jpg` and its crop `zones_hide_bit4_close.jpg`: `SEE=3,8`,
  the first tick a guard sees the tall grass at (3, 8) on WorldTests' island.
  The pale double ring under the crew member on the tall grass is the mark
  read from bit 4; tiles of the zone that hide nobody now carry none.

## One picture per state

`state_unaware.jpg`, `state_suspicious.jpg`, `state_investigating.jpg`,
`state_alerted.jpg`, `state_searching.jpg`, `state_returning.jpg`.

Each is the first tick that state shows on a guard on its feet, with that
guard selected so its zones are drawn. Pip walks to (6, 7) at tick 30 and on
to (2, 10) at tick 200.

`bash tools/render/shoot.sh client/tests/stealth_shots_tests.gd OUT/x.png`
(the default mode, with `OUT` a directory).

## Zones on flat ground and across a height change

- `zones_flat.jpg`: `SEE=6,6`. This is the first tick a guard sees tile (6, 6)
  on WorldTests' island.
- `zones_height.jpg`: `SEE=6,6 RAISED=1`. Guard 0's post at (6, 4) is lifted
  onto raised ground with stairs at (8, 4), so its zones drape from the height
  down onto the flat. On WorldTests' own island no guard ever sees the raised
  ground at (9, 9), so the variant island is needed for this shot.

## Unaware to Alerted and back

`clip_unaware_alerted_back.mp4`: 10.1 s, 540 px wide, about 11.7 fps.

`CLIP=1 GUARD=0 FROM=60 TO=2400 EVERY=20` gives one frame every 20 ticks,
with guard 0 shown. The frames were joined with ffmpeg.

It is a **time-lapse**. In real time guard 0 runs:

| State | From about tick |
|---|---|
| Unaware | 0 |
| Suspicious | 120 |
| Alerted | 150 |
| Searching | 1590 |
| Returning | 2190 |
| Unaware again | 2280 |

That is about 76 s at 30 ticks/s, so the clip compresses it to fit 10 s.

## Accessibility

- `text_200.jpg`: text at 200%.
- `high_contrast.jpg`: high contrast.

Both show guard 1 Investigating at tick 300, with `TEXT=200` and `CONTRAST=1`
respectively. The HUD grows or turns high contrast, and the marker and zones
stay clear.

## Render, look, revise: scoring-sheet line 9 (Density)

Line 9 reads "Many made things, grouped, with the open play area still
clear", scored 0, 1 or 2.

| Round | Change | Line 9 |
|---|---|---|
| 1 | First build: zones, cover marks, meter, icons, heard pointer | 1. The marker was too small to read its meter at play size. |
| 2 | Marker grown (`MARK` 0.7, least size 38 px); the empty groove of each meter step shown | 1–2. Icons and meter read at play size; mid and far zones looked beige on the grass. |
| 3 | Mid and far zones keep more of the alarm's red (`LIGHTEN` 0.22 and 0.45) and are a little stronger (`TONE` 0.66 and 0.44); the pale line between zones is wider and firmer | 2. The three zones read as distinct red bands; the play band is unchanged at 55.64%. The gain over round 2 is modest. |

`round1_investigating.jpg` and `round2_investigating.jpg` sit beside
`state_investigating.jpg` (round 3) for the same moment.
