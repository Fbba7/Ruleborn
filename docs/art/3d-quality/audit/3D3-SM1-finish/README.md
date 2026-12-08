# 3D3-SM1-finish — proof pictures

This task gives every stealth mark the same finish (D27, D30). It also takes
the video audit's three world items (plan D32):

- **The alarm has a visible cause** (L-D4-S31-05).
- **A capture is seen** (D7-S31-08).
- **Marks stay in the playfield** (D4-S23-02).

The screen reads its data and never works out a state. The alarm's causes come
from the extension's read-only `alarm_steps()` (plan D33). It reads the event
log and fields that are already public. Nothing in `sim/` changes, and no
replay byte or checksum changes either. The golden replay tests and the
byte-for-byte test pass as before.

Every picture comes from WorldTests' island after a real landing. Nothing is
staged. The pictures are 540 px wide JPEGs, scaled down from the 1080×2340
renders. The clips are 540×1170 MP4s.

## The three orders (D27, D30)

`bash tools/render/shoot.sh client/tests/stealth_orders_shots_tests.gd OUT/x.png`,
with `OUT` set to a directory and the variables below. Each still printed what
the preview read:

| Picture | Command | Reading |
|---|---|---|
| `order_safe.jpg` | `AIM=9,11 MENU=0` | walk, path safe and sure, nobody hears |
| `order_seen.jpg` | `AIM=6,7 MENU=0` | walk, seen at (2, 8) by guard 1 |
| `order_loud.jpg` | `AIM=5,6 GAIT=2 MENU=0` | run, heard by guards 0 and 1, 34 noise tiles |

The path, the seen point and the noise field are painted marks. They have soft
edges that follow the ground, and they use the game's warm palette, not a flat
red wash. The zones under them now use the same palette.

## Stealth zones before and after (D27, D30)

| Picture | Before (main, f4c11c04) | After (this branch) |
|---|---|---|
| Flat ground, `SEE=6,6` | `before_zones_flat.jpg` | `after_zones_flat.jpg` |
| Tall grass, `SEE=3,8` | `before_zones_hide.jpg` | `after_zones_hide.jpg` |

`bash tools/render/shoot.sh client/tests/stealth_shots_tests.gd OUT/x.png`, with
`SEE` set.

- **Before**, the zones were three steps of one lightened red.
- **After**, they take the game's own warm tokens: alarm red for the near zone,
  energy orange for the mid zone and light peach for the far zone. They read
  as painted pools of sight, told apart by colour as well as strength.
- **The zones ease.** Choosing another guard crossfades them over 0.25 s,
  through a ghost of the last guard's zones (`stealth_ease.gd`).
- **The meter eases.** It fills smoothly toward the suspicion it reads, rather
  than jumping.
- **Reduced motion.** Both changes are instant.

The tests check each of these, and each test failed before its change.

## Clips

- **`clip_state_change_realtime.mp4`**: one state change at the real rate.
  - It runs at 30 frames a second, over ticks 100 to 170 (`CLIP=1 GUARD=0
    FROM=100 TO=170 EVERY=1`, stealth_shots_tests.gd).
  - Guard 0's meter fills smoothly and reaches Alerted at about tick 156, with
    the state's swell.
  - The anchors' clock moves one tick per tick, because the shot script stops
    the view's own process in a clip.
- **`drag_target.mp4`**: the held finger dragged through 14 tiles, at 2
  frames a second.
  - Command: `DRAG="3,9;4,9;5,9;6,9;7,9;8,9;8,10;7,10;6,10;5,10;4,8;4,7;5,7;5,6" MENU=0`,
    with stealth_orders_shots_tests.gd.
  - The preview follows the finger.
- **`alarm_ping_realtime.mp4`**: the alarm's first step at the real rate.
  - It runs at 30 frames a second, over ticks 890 to 940 (`CLIP=1 FROM=890
    TO=940 EVERY=1`, stealth_shots_tests.gd).
  - The clock raises the alarm at tick 900.
  - A rim glows round the alarm panel, and a flat crescent opens under the
    HUD's foot into the playfield, then fades within 1.2 s. The clip was made
    again after look round 7.
- **`bell_ping_realtime.mp4`** and **`bell_ping_strip.jpg`**: a step placed in
  the world at the real rate (send-back M108, item 2).
  - It runs at 30 frames a second, over ticks 60 to 170 (`CLIP=1 BELL=1
    FROM=60 TO=170 EVERY=1`, stealth_shots_tests.gd). `BELL=1` stands a bell
    post at (1, 0), beside the landing at (0, 0), and Pip walks onto it at
    tick 60.
  - Pip bumps the bell at tick 64, before the clock's first rise at tick 900.
    The ring opens on the ground at the bell post, the bell badge ("+1")
    stands above it, the alarm panel's rim pulses, and the panel reads 1 / 6.
  - The strip shows ticks 63, 65, 70, 84 and 110.
- **`capture_realtime.mp4`** and **`capture_strip.jpg`**: a capture at the
  real rate (send-back M108, item 3).
  - It runs at 30 frames a second, over ticks 686 to 760 (`CLIP=1 FROM=686
    TO=760 EVERY=1`, stealth_shots_tests.gd, Pip's default walk).
  - Pip (the Scout) has been down since tick 396 and is caught at tick 696.
    The red ring bursts at its spot, the callout "Your Scout was caught"
    stands there for 2 s, and the Scout stays in the world. The camera does
    not move: the island sits at the same place in every frame.
  - The strip shows ticks 695, 697, 700, 716 and 755.

## The alarm has a visible cause (L-D4-S31-05)

A step is a rise of `alarm()`, read once a tick (`stealth_alarm.gd`). Each step
gets its cause from `alarm_steps()`. In the simulation, the alarm rises for one
of three causes:

| Cause | When | What the screen shows |
|---|---|---|
| `Clock` | One level every 30 s from tick 0. It has no place in the world. | A half ring hangs from the alarm panel's foot into the playfield, the panel glows, and a clock badge hangs under the panel. |
| `Found` | A guard finds a knocked-out guard. | A ring on the ground at the body's tile, and one on screen; the panel glows, and an eye badge stands above the ring. |
| `Bell` | A crew member bumps a bell post. | A ring on the ground at the bell post's tile, and one on screen; the panel glows, and a bell badge stands above the ring. |

A guard seeing the crew does not raise the alarm by itself, and neither does a
ward. So the card's "the guard who saw, the ward that rang" applies only to the
`Found` and `Bell` causes; this note was SM1-R7, answered by D33. Most steps in
a heist are the clock's.

- **Under a panel or off the frame.** A step placed there rings whole, moved
  onto the playfield.
- **Behind the camera.** A step whose source is there rings from the panel.
- **Reduced motion.** The rings stand still and fade.

`alarm_steps()` has cargo tests:

- The replay stays byte for byte while `alarm_steps()` is read every tick.
- Each cause is read correctly from a hand-written log.

Its row is in `data-spec.md`, as an addition.

## A capture is seen (D7-S31-08)

When a member is caught, the screen shows two things at its spot:

- a red ring that bursts for 0.3 s;
- a callout naming who was caught ("<role> caught"), which stays for 2 s.

They are read from `crew()` once a tick (`stealth_events.gd`). The member stays
in the world, and the camera does not move. Since round 3, the callout steps
clear of any figure or chip drawn in the same frame.

`round2_caught_crop.jpg` and `round3_caught_crop.jpg` show the callout, and
`capture_realtime.mp4` shows the whole capture at the real rate (Clips). The
audit's wording "caught - seen by guard" does not match the rules: a member is
caught when it is down too long, or still inside at the clock. So the callout
names only who.

## Marks stay in the playfield (D4-S23-02)

These marks step off the HUD's panels into the visible playfield, in both the
heist and the replay:

- the guard chips and crew chips;
- the guards' words;
- a capture's ring and callout;
- the alarm's rings.

The anchors layer draws under the HUD, so nothing is drawn over a panel. The
replay lists its panels through a two-line `keep_off` hook in
`replay_screen.gd`, which is a lead exception (SM1-R8).

| Picture | Command |
|---|---|
| `d4_heist.jpg` | heist_play at round 7: the alarm's crescent hangs under the hint, the lowest panel above the playfield, and the panel's rim glow stays on the panel |
| `d4_replay.jpg` | `TICKS=906 FRAMES=1 bash tools/render/shoot.sh client/tests/shots/screen_replay.gd`: the replay just after the clock's step |

## heist_play, the main picture (D32)

heist_play now plays to the alarm's first rise (`STEP=1`), and crew member 0
is aimed at (8, 10) (`ORDER=8,10`), so the picture shows an aimed order and an
alarm step. These two flags live in `client/tests/shots/screen_heist.gd` and
`tools/render/audit.py`, which are lead exceptions (SM1-R8).
`same_moment_heist_play.jpg` is this branch rendered at main's own moment,
without `STEP` or `ORDER`.

**Blind before-and-after.** A judge was given the two pictures as A and B in a
hidden order, and was not told which was the after:

| Check | Pair | Result |
|---|---|---|
| Round 1 | `before_heist_play.jpg` and `round1_heist_play.jpg` | the after is better, gain **clear** |
| Final (round 3) | `before_heist_play.jpg` and `round3_heist_play.jpg` | the after is better, gain **clear** |
| Round 4, same moment (A main, B branch) | main's code and round 4's, both at heist_play's new moment | the branch is better, gain slight |
| Round 4, same moment (A branch, B main) | the same two, order swapped | main is better, gain slight |
| Round 5 (A main, B branch) | the same moment, round 5 | main is better, gain slight; line 9: 1 and 1 |
| Round 5 (A branch, B main) | the same two, order swapped | the branch is better, gain slight; line 9: 1 and 1 |
| Round 6 (A main, B branch) | the same moment, round 6 | the branch is better, gain slight; line 9: 1 and 1 |
| Round 6 (A branch, B main) | the same two, order swapped | the branch is better, gain slight; line 9: 1 and 1 |
| Round 7 (A main, B branch) | the same moment, round 7 | main is better, gain slight; line 9: 1 and 1 |
| Round 7 (A branch, B main) | the same two, order swapped | the branch is better, gain slight; line 9: 1 and 1 |
| Round 8 (A main, B branch) | `before_heist_play.jpg` (main at its own moment) and `round8_heist_play.jpg` | the branch is better, gain **clear** |
| Round 8 (A branch, B main) | the same two, order swapped | the branch is better, gain **clear** |
| Round 8, same moment (A main, B branch) | main's code and round 8's, both at tick 907 | the branch is better, gain **clear**; whole picture 12 and 13 |
| Round 8, same moment (A branch, B main) | the same two, order swapped | the branch is better, gain **clear**; whole picture 13 and 11 |

The D32 check is the before-and-after: before the task against after it, read
**clear** at round 1 and at round 3. From round 4 on, each round was also
judged against main's code at the same moment, twice with the order swapped.
That is a stricter check: main already has 3D3-SM1-orders, and the moment
shows the alarm step, which main draws with no mark at all. Those reads are
slight either way. The judges mark the alarm signal and the caught chip as
the branch's plus and its finish as its minus.

**Round 8 (send-back M108)** reads **clear** in all four checks, against
main at its own moment and against main's code at the same moment, each with
the order swapped. The alarm step's cause now reads at play size:

- **A cause badge.** Each step shows what raised the alarm: a clock, an eye
  or a bell, with "+1" (one level). It stands 1.8 s, pops in over 0.15 s (not
  under reduced motion) and fades over its last 0.4 s. A step from the panel
  hangs its badge under the panel; a placed step stands it above its ring. At
  a phone's metre (72 px) it is 0.94 m tall, with a soft alarm halo. Its test
  asks for at least 0.7 m (50.4 px) at a phone's metre.
- **The panel's rim holds.** The rim stays at full for 0.8 s after a step,
  with a light core, then fades over 0.8 s (it was 0.6 s, fading at once).
  The ripple runs 2.0 s (was 1.2 s), and its stroke is 0.13 m (was 0.09 m).
  Its test checks the pulse at 0.5 s, where the old timings gave 0.17.

At tick 907 the step is the clock's first rise (`alarm_steps()`:
`{level 1, tick 900, cause Clock}`, printed by the shot), so the badge's
clock is the true cause. The round 8 judges listed these minuses for the
branch:

1. The clock badge sits beside the "Your Carrier was caught" callout, and two
   judges read the two as different causes for one step. They are: the
   capture does not raise the alarm here, the clock does. The callout is the
   capture item's (D7-S31-08), and it is the same on main.
2. The callout's words are small at 540 px.
3. Nothing ties the panel's badge to the world, because a clock step has no
   place in the world.
4. The rim's halo reaches under the "Tap crew, then ground" hint, which
   stands right under the alarm panel (round 7's first minus, passed to the
   lead).

The final judge listed these minuses:

1. The large red half ring from the alarm panel sat over the sky. It read as a
   mark that had escaped, behind the alarm panel, the hint and the top HUD.
   Look round 4 answers this.
2. A vignette darkens the corners. That is LL1's `look_vignette.gdshader`, not
   SM1's file, and it is passed to the lead for LL1.
3. The vault cluster is busy.
4. The two pictures show different moments (2:25 and 1:59).

The round 7 judges listed these minuses for the branch:

1. The red crescent under the "Tap crew, then ground" hint reads as a stray
   shape, cut off from the alarm panel. The crescent is in the playfield (its
   top is the hint's foot, a panel in the screen's `keep_off`), but the hint
   stands between it and the alarm panel. A cleaner fix would move the hint
   off the alarm panel's column, or draw the signal on the HUD's layer. Both
   are in `heist_hud.gd` or the HUD, not SM1's files, so they are passed to the
   lead.
2. The rim round the alarm panel crowds the timer and the hint.
3. The caught chip's words are small and crowd the crew. The crew bar's
   portrait shows no caught state; that is the HUD's.
4. The zone's red to orange runs hot against the ground (one judge), or smears
   over the caught Carrier (the other).

On main the same judges marked the missing alarm signal, the missing caught
message and the hard-edged zone strip.

## Q1, Q4, Q6 and the budgets (rule 5)

`python3 tools/render/audit.py OUT --only heist_play,heist_world,heist_close,heist_dusk`
was run on main (`before_audit.json`, main 184093e1) and on this branch at
its final code (`after_audit.json`, a5b3c643: the code of 2a707b1, after the
code review). Main's tip is not an ancestor of the branch, so `audit.py`
records the branch head as `main` in the after run; main's code has not
changed since 184093e1. The four `after_heist_*.jpg` stills are that run's.

`audit.py compare` finds one difference, in heist_play, and none in
heist_world, heist_close or heist_dusk. That difference is rule 5's expected
one: heist_play's moment moved (`STEP=1`, `ORDER=8,10`), so the figures stand
in other places. Rendered at main's moment, the picture matches main
(`same_moment_heist_play.jpg`).

| | Before (main) | After (this branch) |
|---|---|---|
| heist_play, heist | 84624 triangles (56820 mesh), 89 draw calls | 84934 triangles (57130 mesh), 90 draw calls |
| heist_play, frame | 155802 triangles, 139 draw calls | 157980 triangles, 143 draw calls |
| heist_world, heist_close, heist_dusk | 150526 / 137530 / 150574 frame triangles | the same, budget lines unchanged |
| heist_play, band / panels | 0.5564 / 0.2645 | 0.5564 / 0.2645 |
| Q11, all four pictures | clear (heist_close's guard g0 is off the frame) | the same |

- **The added cost is the aimed order.** It adds 310 triangles and one draw
  call in the heist, from crew member 0's path and target marks. The extra
  frame cost comes from the HUD at the new moment. The stealth marks
  themselves are drawn in 2D.
- **Q1 (world share on the heist, at least 55%):** heist_play's band is
  0.5564, as on main.
- **Q4 (no pile-ups, every head and marker at least 80% seen):** the audit's
  Q11 reads clear for each chip and target, as on main. The marks step clear
  of the panels (D4-S23-02), and the capture's callout steps clear of figures
  and chips (round 3, with a test).
- **Q6 (one marker per actor, one per objective):** no marker is added. A
  capture's callout stands for 2 s at the member it names, an alarm step's
  ring runs 2.0 s and its cause badge stands 1.8 s; none is a standing marker.

## Rule 4 pairs

The "after" picture of each pair is on this branch.

| Picture | Before | After |
|---|---|---|
| Play zoom (main picture) | `before_heist_play.jpg` | `after_heist_play.jpg` |
| Close | `before_heist_close.jpg` | `after_heist_close.jpg` |
| World | `before_heist_world.jpg` | `after_heist_world.jpg` |
| Dusk | `before_heist_dusk.jpg` | `after_heist_dusk.jpg` |
| Zones, flat | `before_zones_flat.jpg` | `after_zones_flat.jpg` |
| Zones, tall grass | `before_zones_hide.jpg` | `after_zones_hide.jpg` |

## Look rounds (scoring sheet line 9, Density)

Line 9 reads: "Many made things, grouped, with the open play area still clear"
(scored 0 to 2). This task adds no made things to the world, so the line is
scored on whether its marks group with what they mean and leave the play area
clear.

| Round | Picture | What changed | Line 9 |
|---|---|---|---|
| 1 | `round1_heist_play.jpg`, `round1_alarm_crop.jpg` (d6d5f896) | The first heist_play with an alarm step. The half ring from the panel rose above the playfield's top, over and behind the panels beside it. | 1 |
| 2 | `round2_heist_play.jpg`, `round2_alarm_crop.jpg`, `round2_caught_crop.jpg` (fab1467b, 7f2c75c6) | The half ring hangs from the room's top, and its ends are cut at the playfield's sides. A placed step off the frame rings whole on the playfield. Its test failed first. | 2 |
| 3 | `round3_heist_play.jpg`, `round3_caught_crop.jpg` (166f3e60) | The capture's callout steps clear of figures and chips. Its test failed first. heist_play does not change, because nothing overlapped there, so the score stays as it was. | 2 |
| 4 | `round4_heist_play.jpg`, `round4_alarm_crop.jpg` (fea385f1) | This round answers the final judge's first minus. The half ring from the panel opens at most 1.2 m past the panel's half width, down from 2.5 m, so it reads as a ripple from the alarm panel rather than a ring loose in the sky. Its test failed first (148.4 px against the most allowed, 124.0 px). `alarm_ping_realtime.mp4` was made again at this round. | 2 |
| 5 | `round5_heist_play.jpg`, `round5_alarm_crop.jpg` (6713aba0) | The ripple from the panel runs flat under the HUD's foot, no deeper than 0.6 m, and the glow is a hollow frame. Its test failed first (111.0 px deep against the most allowed, 36.0 px). Judged blind against main: slight either way. | 1 |
| 6 | `round6_heist_play.jpg`, `round6_alarm_crop.jpg` (2016f51a) | The glow is a rim that hugs the panel, at most 0.14 m out. Its test failed first (22.1 px against the most allowed, 10.8 px). Both blind judges preferred the branch, gain slight. | 1 |
| 7 | `round7_heist_play.jpg`, `round7_alarm_crop.jpg` (66057614) | The ripple tapers to nothing at both ends, a crescent rather than a line running behind the panels. Its test failed first (12.0 px wide at the ends, the same as the middle). `alarm_ping_realtime.mp4` was made again. Blind against main: slight either way. | 1 |
| 8 | `round8_heist_play.jpg`, `round8_alarm_crop.jpg` (send-back M108) | A cause badge per step (clock, eye or bell, "+1"), sized for a phone's metre, with a halo; the panel's rim holds at full for 0.8 s with a light core; the ripple runs 2.0 s with a thicker stroke. The badge's size test failed first. Blind: the branch is better, gain **clear**, four checks of four. | 1 |

Rounds 1 to 4 were scored by SM1. Rounds 5 to 7 carry the blind judges' line 9
score, the same for both pictures: the line counts the world's made things,
which this task does not add.
