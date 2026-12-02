# SM1 stealth markers: progress

- Status: Green. Ready at ccce013c (full checks PASS 01:38 UTC, 2 December 2026).
- Progress: 0 of 2 tasks merged; 0 items passed by the gate.
- Done: the zones, cover marks, meter, six icons and heard pointer are built, with 9 client tests (all pass headless).
- Next: the verifier's review and the merge; then 3D3-SM1-orders.
- Blocked by: none (SM1-R3 answered by M78; 3D3-DT1-cover merged).
- Owner decision needed: none.

| Deliverable | State |
|---|---|
| Three zones from `zones()` | built, tested |
| Hiding places from `cover()` bit 4 (D23) | built, tested; picture re-rendered from bit 4 (`zones_hide_bit4.jpg`) |
| Meter on the guard's marker | built, tested |
| Six state icons | built, tested |
| Heard | built, tested |
| Proof pictures and clip | done: six states, flat and height, 10 s clip, text 200% and high contrast, before and after |

## Handoff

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
