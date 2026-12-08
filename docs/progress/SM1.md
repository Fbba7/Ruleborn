# SM1 stealth markers: progress

- Status: ready (send-back M108 done), ready_sha 17a2ec83, full checks PASS (8 December 05:48Z). 3D3-SM1-finish (D27, D30, D32, D33), Opus 5.5 at effort high.
- Progress: eight look rounds; main merged (aba030d3, c7aa80a9); proofs in `docs/art/3d-quality/audit/3D3-SM1-finish/`.
- Done: the alarm's cause (steps from `alarm_steps()`, a ping at the source, a cause badge readable at play size, a crescent from the panel, the panel's rim pulse); a capture seen (burst and callout at the spot, with a clip); a placed bell ping clip; marks kept in the playfield, heist and replay; the zones' ease; heist_play with an aimed order and an alarm step (round 8: clear).
- Next: the lead's verifier. For the lead to confirm: the kept `alarm_steps()` row in data-spec.md (D33), and SM1-R8's exceptions.
- Blocked by: none.
- Owner decision needed: none.

## Handoff

### 3D3-SM1-finish, send-back M108, 8 December 2026

- Acked M108 at cycle 273. Fresh session on Opus 5.5 at effort high.
- **(1) The alarm step's cause reads at play size** (d76f487). Each step
  hangs a cause badge (a clock, an eye or a bell, with "+1"): under the panel
  for a step with no place, over its ring for a placed one. It is 0.94 m tall
  at a phone's metre, stands 1.8 s, pops in over 0.15 s (not under reduced
  motion) and fades over its last 0.4 s. The panel's rim holds at full for
  0.8 s, with a light core, and the ripple runs 2.0 s with a 0.13 m stroke.
  heist_play round 8 reads **clear** in all four blind checks (README,
  "heist_play, the main picture").
- **(2) A placed ping clip** (0a6b01e): `bell_ping_realtime.mp4` and
  `bell_ping_strip.jpg`. `BELL=1` on the stealth shots stands a bell post
  beside the landing and walks Pip onto it; the bell rings at tick 64: a ring
  at the post, the bell badge over it, and the panel's rim pulsing as the
  panel reads 1/6.
- **(3) A capture clip** (0a6b01e): `capture_realtime.mp4` and
  `capture_strip.jpg`. The Scout is caught at tick 696: the burst, the
  callout "Your Scout was caught", the member still in the world, and the
  camera steady.
- **Data spec** (a0997c1): back to the one `alarm_steps()` row (data-spec.md,
  the row after `alarm()`, D33), with its known limits in it. **For the lead
  to confirm** that this is the row it meant to keep.
- **Code review** (requesting-code-review, on c32f0989..5f7854c1), handled
  with receiving-code-review:
  - Confirmed and fixed (2a707b1, test first): steps at the same moment with
    different causes shared one badge, so one cause was hidden; placed steps
    at one place stacked duplicate badges. Now a badge is shared only by the
    same moment, cause and place, and different causes stand side by side
    under the panel. New test `_badges_keep_causes` failed first.
  - Confirmed and fixed (2a707b1): the badge test read its calm scale past
    the pop and its "gone" past the ping, so neither proved anything. It now
    checks the pop against reduced motion while fresh, the fade halfway
    through the last FADE, and gone at BADGE while the ping still runs.
  - Confirmed and fixed (17a2ec83): the README's audit table quoted a
    four-shot run that the committed `after_audit.json` did not hold. The
    four-shot audit was rendered again at the final code (a5b3c643, the code of 2a707b1) and the table, the provenance and the four after stills updated; compare finds only heist_play (its moved moment).
  - Fixed: the README's "failed first" figure for the badge test was wrong;
    `_belled` now guards a replay that reaches no landing tile (bc8b9e0).
  - Left as minor, not fixed: the pop scale is applied after the badge is
    kept inside the playfield, so at full pop a badge at the edge can reach
    0.15 of its size past it for 0.15 s; a placed badge pushed down by the
    playfield's top can stand over its own ring.
- The full checks on 5f7854c1 failed only at the client lint (one test line
  over 120 characters), fixed in 2a707b1.
- **SM1-R8's lead exceptions** (outside SM1's files, applied on this branch
  so the checks run): `client/scripts/replay_screen.gd` (2 lines, the replay's
  `keep_off`), `client/tests/shots/screen_heist.gd` (STEP and ORDER),
  `tools/render/audit.py` (heist_play gains `STEP=1 ORDER=8,10`),
  `client/ext/src/lib.rs` (read-only `alarm_steps()`, with cargo tests) and
  the `alarm_steps()` row in `docs/art/3d-quality/data-spec.md`.
- **Known limits:**
  - `alarm_steps()`'s edge cases, as its data-spec row says: a found guard's
    tile is read as the guard lies now; a bell's ring is timed by the sheet's
    Delay now; a level the log cannot tell apart reads `Clock`.
  - The replay's eye-marker tail can touch a panel's edge. Not cheap to fix
    (the tail is drawn from the marker's anchor, outside the keep-off rects'
    test), so it stays a known limit.
- **The judges' minuses** (round 8, in the README): the clock badge beside the
  capture callout read as two causes to two judges (they are: the capture
  does not raise the alarm there); the callout's words are small at 540 px;
  a clock step has no place to tie the badge to; the rim's halo reaches under
  the "Tap crew, then ground" hint (heist_hud.gd, passed to the lead in
  round 7).
- Full checks on 17a2ec83: the first run failed only at the world models'
  export test (WM1-R2), because this fresh container had no
  `tools/art/node_modules` for `run_checks.sh` to copy into the sandbox;
  `npm ci` in tools/art, then the re-run **PASS** (05:48:33Z, All checks
  passed), recorded with run_checks. **ready_sha 17a2ec83**, in the status
  file and backlog.json. Later commits touch only SM1.md, the status file and
  backlog.json.

### 3D3-SM1-finish, 7 to 8 December 2026

- Claimed at 22:55Z. SM1-R7 to the overseer before any alarm code: the
  simulation raises the alarm by the clock (every 30 s), a found body or a
  bumped bell post; the spec gives the level only. The overseer answered with
  D33 (OV-R16, passed on as M106, acked).
- **What was built** (new `client/world/stealth_alarm.gd`,
  `stealth_events.gd`, `stealth_ease.gd`; changes to `stealth_anchors.gd`
  and `stealth_zones.gd`):
  - **The alarm has a visible cause** (L-D4-S31-05). Each rise of `alarm()`
    since the last tick read is a step. Where `alarm_steps()` gives a place
    (a found body, a bell post rung) the step pings at that tile: a ring on
    the ground and one on screen, stepped onto the playfield when the source
    is off the frame or under a panel. A step with no place (the clock's)
    opens a flat, tapered crescent under the HUD's foot. The alarm panel's
    rim pulses with every step. Under reduced motion the rings stand still
    and fade. `alarm_ping_realtime.mp4` shows the clock's step at tick 900.
  - **D33:** `alarm_steps()` in `client/ext/src/lib.rs` only reads. It shares
    each alarm event's levels out from what the world already holds (its log,
    its clock, its bells and its guards) and names each one's cause and place,
    with no change to `sim/`, to replay bytes or to checksums. A cargo test
    reads it every tick and finds the replay byte for byte the same. The golden tests and the
    extension's byte-for-byte test are unchanged (GOLDEN_LEN 697). Its row in
    `data-spec.md` is additive. Both are lead exceptions (SM1-R8).
  - **A capture is seen** (D7-S31-08): a burst and a callout at the caught
    member's spot. The callout steps clear of figures and chips. The camera
    does not move.
  - **Marks stay in the playfield** (D4-S23-02): the anchors layer draws under
    the HUD, and every ring, chip and callout steps clear of the screen's
    panels. The replay lists its panels through a two-line `keep_off` hook in
    `replay_screen.gd` (exception SM1-R8). See `d4_heist.jpg` and
    `d4_replay.jpg`.
  - **D27 and D30 for every mark:** zones ease in and out when a guard is
    chosen (`stealth_ease.gd`); the soft painted edges of 3D3-SM1-orders now
    hold for the zones too. The three order pictures, the zones before and
    after, the Unaware-to-Alerted clip and the drag clip are in the proofs.
  - **heist_play** plays to the alarm's first rise (`STEP=1`) with crew 0
    aimed at (8, 10) (`ORDER=8,10`), in `screen_heist.gd` and `audit.py`
    (exceptions SM1-R8).
- **Look rounds, line 9 (Density):** R1 1, R2 2, R3 2, R4 2 (scored by SM1);
  R5 1, R6 1, R7 1 (the blind judges' score, the same for main's picture).
  The line counts the world's made things, which this task does not add.
- **Blind before-and-after (D32):** before against after read **clear** at
  round 1 and at round 3. Against main's code at the same moment, judged twice
  with the order swapped, rounds 4 to 7 read slight either way: R4 split, R5
  split, R6 the branch both times, R7 split.
- **For the lead (not SM1's files):**
  - The round 7 judges' first minus is that the crescent sits under the
    "Tap crew, then ground" hint, cut off from the alarm panel by it. The
    crescent is in the playfield (the hint is in `keep_off`). A cleaner read
    needs the hint off the alarm panel's column (`heist_hud.gd`
    `slim_panels`), or the signal drawn on the HUD's layer. Default: left as
    it is, for review R5.
  - The vignette and the red edge in every heist picture are LL1's
    (`look_vignette.gdshader`, `world_look.gd`).
  - `FxPen.style_box` fills its centre grey even when `draw_center` is off;
    SM1's chips avoid it. It is in `fx_pen.gd`, not SM1's file.
  - The crew bar's portrait shows no caught state; that is the HUD's.
  - Known order dependence: the foresee check of `StealthOrdersTests` fails
    when that suite runs alone (the landing queued by `land_here` leaves the
    first reading at crew position (0, 0)). It fails the same way on main and
    passes in the full suite. It was not changed.
- **Review R5:** 3D3-SM1-orders is shown to the owner with this task (D33).
- **Code review** (requesting-code-review, a reviewer on the diff from main
  to 90b888f4; receiving-code-review on its report). Two important findings,
  both fixed test first:
  - **The cost of keeping marks off the panels** (§21.3). Each mark's
    `into_playfield` read the screen's panels again and searched even when
    the mark was clear of them. Now a paint reads the panels once
    (`_paint` caches `_all_panels`, deduped), and a mark on screen and clear
    of every panel returns at once, with no search. The results are the
    same: the zero move was the search's first try and cost nothing. Test:
    `_panels_once` (stealth_finish_tests.gd) failed with 10 panel reads in a
    paint and a search for a clear mark, and now passes.
  - **No end-to-end test of a placed cause.** Every placed-step test stubbed
    `causes`. `_bell_rung` (stealth_alarm_tests.gd) lands a crew member next
    to a real bell post and walks onto it. The extension's own
    `alarm_steps()` names the bell at its tile (tick 63, before the clock),
    and the ping stands on that tile. A mutation of the expected cause makes
    it fail.
  - **Minor findings left for the lead** (default: follow-ups after R5):
    callouts can overlap one another when the clock catches the whole crew at
    once; `_on_screen` matches a crew member to its chip by position; the
    replay's `keep_off` depends on the order of the screen's children; a
    "Found" step pings at the body, not at the guard who found it; each
    placed step draws two rings (ground and screen), for R5 to judge.

### Send-back M100 (verifier at 1c64928f), 2 December 2026, cycle 260

- **Must-fix (bcdeb912).** `foresee()` no longer runs each tick. The preview
  is keyed on the aimed crew member, the target tile and the realm; a change of
  gait reads `noise()` alone. The check counts the dry runs over 60 ticks
  under the open menu. Header and check names now say what the code does.
- **Cheap points (5f066982).** A check for the wall tone (a `wall_pass`
  stretch drawn in the wall's lilac); the README says the path comes from
  `route()`; the mid and far zones step up (drawn at 0.50 and 0.38 opacity,
  from 0.41 and 0.27; failing check first); the noise field falls only to 0.70
  at its reach (failing check on the middle corner first). Look round 4 on
  line 9: 2 (`round4_zone_tones_crop.jpg`).
- **Base merged** (3c634e17, origin/claude/videogame-project-analysis-ewkkk2).
- **Code review (requesting-code-review), fixed in 5ab900d2:**
  - Important: a crew member walking on under the open menu kept a stale
    reading, so the path's seen point was the one from where it stood when the
    menu opened. The key now holds the crew member's tile: one new reading a
    tile it crosses (the check saw 15 tiles and 14 readings in two seconds, the
    target tile having no path), none while it stands, and the line starts at
    its feet. Check: "a crew member walking under the open preview takes one
    new reading a tile it crosses, never one a tick" (seen failing first).
  - Important: HeistController restarts its one replay in place, so the
    instance id alone missed a new realm. The key adds `realm_code()` and
    `size()`, and a tick going backwards reads again. Check: "reads the heist
    again when its replay restarts in place" (seen failing first).
  - Minor: wording in the header and README.
  - Left as they are (minor): the line can lead the figure by one tick
    between readings; the wall-tone check's threshold margin.
- The proof stills are unchanged by 5ab900d2 (no tick passes after the aim in
  the shot scripts). Rule 5 as before: the audit figures equal main's.
- **Follow-up for the lead (M96, SM1-R6):** at TEXT=200 the gait menu
  (heist_screen.gd, `open_gait_menu`, not SM1's file) runs off the left edge
  ("rouch"). Q8 merges without it; a small fix task for the menu's owner.
- Full checks PASS on 5ab900d2 (09:09:57Z, All checks passed), recorded with run_checks; ready_sha set. Later commits touch only SM1.md and the status file. owners.py diff lists only the two .uid files of SM1-R4.

### 3D3-SM1-orders (Q8), first rounds, 2 December 2026

The order preview. While a player holds the ground with a crew member chosen,
the screen shows where that order would take them:

- the path from `route()`;
- the first point a guard would see them, and which guard, from the dry run of
  `foresee()`;
- the gait's noise from `noise()`, and the guards that would hear it.

The screen only reads these. It draws them in the zones' soft painted finish
(`stealth_paint.gd`), and the zones lose their hard tile outlines.

**Files and hooks.** The new files are `client/world/stealth_preview.gd`,
`client/world/stealth_paint.gd`, `client/tests/stealth_orders_tests.gd`,
`client/tests/stealth_orders_shots_tests.gd`, and the proofs in
`docs/art/3d-quality/audit/3D3-SM1-orders/` (with a README). The hooks are the
SM1-R4 lines: a world_view.gd `aimed` signal, and heist_screen.gd's
`StealthPreview.hook(self)`.

**Look rounds on line 9 (Density, 0 to 2).**

| Round | Look | Score |
|---|---|---|
| 1 | Pale noise at alpha 0.5 or less: invisible on lit grass | 1 |
| 2 | Amber #F2AE3A, stronger: shows, but reads as a muddy stain | 1 |
| 3 | Warm yellow #FFD447, heard rings in its darker tone | 2 |

Round 1 gave the failing check "a loud order's noise field is strong at its
source, so it shows on lit ground (Q8)".

**Rule 5.** audit.py figures are identical on main and this branch for
heist_play, heist_world, heist_close and heist_dusk. Only the budget line
differs: heist_play draws 70 fewer mesh triangles.

**Code review (requesting-code-review).** It found three real faults. Each was
fixed after a failing check (check "the open preview follows the heist tick by
tick, a finger pressed on a gait's button aims that gait, and holding a crew
member aims nothing"):

- **A held crew member's menu drew a preview.** The menu was told apart by its
  button count, and Stop/Drop also has 3 buttons. The screen now reads
  `crew()` for an active member on the held tile.
- **The preview went stale while the heist ran under the open menu.** It now
  reads again on each new tick, from `StealthZones.sight` (`StealthPreview.follow`).
- **The gait buttons never reached the preview.** A finger pressed on a
  gait's button now aims that gait before the release gives the order, so the
  unsure tone of SM1-R5 can show on screen.

The drag check now asks for exactly one dry run per tile. Left as is:

- the gait menu's haptic tap on each tile while dragging (heist_screen.gd, not
  SM1's file);
- the gait menu running off the screen at 200% text (SM1-R6).

- Full checks PASS on 1c64928f (07:00:59Z), recorded with run_checks; ready_sha set. Later commits touch only SM1.md and the status file.

### 3D3-SM1-stealth (merged at 9cbd538a)

- Last verified commit: ccce013c (pre-check green, 2026-12-02T01:38:57Z). Later commits touch only SM1.md and status/SM1.json.

First session, 1 December 2026: task claimed.

20:58 UTC: `client/world/stealth_zones.gd` (ground: the shown guard's zones from `zones()`, cover marks from `cover()` in shown zones only, heard ripples held 1.5 s, other guards' thin cones) and `client/world/stealth_anchors.gd` (each guard's one chip: a three-step meter ring toward 200/600/1000, the state's icon, a heard pointer; a 0.3 s swell on a change of state, none under reduced motion). The corner-of-eye tiles go on the sight-edge mesh, so the overlay keeps exactly the seen tiles (world_tests' 21.12 check stays as it is). Hooks: request SM1-R1 in the status file.

21:08 UTC: `client/tests/stealth_shots_tests.gd` renders the proof stills from a real rehearsal (each of the six states the first tick a guard reaches it; a clip mode for frames). Round 2: the marker was too small at play size for the meter to read (about 30 px across); it is now 0.7 of a metre on screen, at least 38 px, lifted to clear the head. The audit set against main (6e09a943): heist_play's clear band 55.64%, every Q11 rating unchanged.

21:45 UTC: round 3. The mid and far zones keep more of the alarm's red and are a little stronger, and the line between zones is firmer. The proof set is in `docs/art/3d-quality/audit/3D3-SM1-stealth/` with a README that says how each picture was made: six states, flat and height (a RAISED island variant, since no guard on WorldTests' island sees its raised ground), the 10 s clip (a time-lapse of guard 0's 76 s from Unaware to Alerted and back), text 200% and high contrast, and before and after. The audit set is unchanged: heist_play band 55.64%, and Q11 the same as on main.

Line 9 (Density) by round: round 1 scored 1 (the marker was too small); round 2 scored 1–2 (it reads at play size, but mid and far zones looked beige); round 3 scored 2 (three distinct red bands, though the gain is modest).

22:25 UTC: code review (requesting-code-review) fixed. Heard sounds are kept per view and per replay, so a new replay clears them even at the same tick and one view no longer clears another's (`StealthZones._mine`). The swell memory resets on a new replay (`StealthAnchors.follow`). The marker-bounds check now proves the heard pointer widens the chip (check 379). New check 381. Base merged (1d4ac081), taking in D23: hiding places now come from `cover()` bit 4, "hides now", and the feature bits 2 and 3 alone mark nothing (check 373, seen failing first). Bit 4 arrives with 3D3-DT1-cover (request SM1-R2). Left as they are, all low: the corner-of-eye tones, icon polygons built each frame, and ScreenClearTests running inside StealthTests (run.gd is at gdlint's 1000 lines).

2 December 2026, 01:05 UTC, resume: base merged (ddd47ab1; run.gd conflict resolved by keeping LL1's LookLightShadowsTests line and StealthTests in place of ScreenClearTests, 1000 lines). The marks already read bit 4 only (deb4c558). Acked M77 and M78. Added the one screens.data_files line for client/world/stealth_anchors.gd in tools/ui_bake/budgets.json (a pure one-line insertion, 4ae916e0). Re-rendered the hiding-ring picture from bit 4 (`zones_hide_bit4.jpg`, `SEE=3,8`; ccce013c). Line 9 score of the bit-4 picture: 2, as round 3 (the ring is the same mark, now only where a crew member hides now). Full checks started on ccce013c. owners.py diff lists only SM1-R1's hook lines (run.gd, world_view.gd) and the two client/world .uid files, all in SM1-R1.

01:42 UTC: full checks PASS on ccce013c (All checks passed, DONE exit=0); recorded; ready_sha set; agent_state waiting.

## Tried and failed

Nothing yet.

### 2026-12-01 22:58Z — full checks: one failure, waiting on a ruling

Full checks on f502ffe7 failed only at check_screens: "RISE
client/world/stealth_anchors.gd: 7 draw (recorded 0)". The seven FxPen calls
draw each guard's meter, state icon and heard pointer from `guards()`, which
reads as data drawing (kit-spec section 4.5), but `tools/ui_bake/budgets.json`
is not SM1's file and is not edited here. Request SM1-R3 asks the lead and K1
to rule (data_files, a recorded raise, or a kit component). Until then
`ready_sha` stays null and SM1 is `waiting`. Once the ruling is on main: merge
the base, re-run the full checks, record, set `ready_sha`.
