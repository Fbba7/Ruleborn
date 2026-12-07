# SM1 stealth markers: progress

- Status: claimed. 3D3-SM1-finish (D27, D30, D32: the finish of every stealth mark, the alarm's cause, a capture seen, marks kept in the playfield), Opus 5.5 at effort high; started 7 December 2026, 22:50Z.
- Progress: branch merged with main (184093e1); task claimed; M104 acked.
- Done: nothing built yet.
- Next: before pictures from main; TDD the capture burst and callout, the playfield clip, the zone ease, the meter and state swell; the alarm ping.
- Blocked by: none. SM1-R7 (the alarm's cause is not in the frozen spec) is with the overseer, due 8 December 14:00Z, not blocking the rest.
- Owner decision needed: none.

## Handoff

### 3D3-SM1-finish, 7 December 2026

- Claimed at 22:55Z. SM1-R7 to the overseer before any alarm code: the
  simulation raises the alarm by the clock (every 30 s), a found body or a
  bumped bell post; the spec gives the level only.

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
