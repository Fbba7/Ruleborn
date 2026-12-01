# SM1 stealth markers: progress

- Status: Green. The last push claims 3D3-SM1-stealth.
- Progress: 0 of 2 tasks merged; 0 items passed by the gate.
- Done: the zones, cover marks, meter, six icons and heard pointer are built, with 9 client tests (all pass headless).
- Next: merge main, the full checks, then hand off.
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | State |
|---|---|
| Three zones from `zones()` | built, tested |
| Hiding places from `cover()` | built, tested |
| Meter on the guard's marker | built, tested |
| Six state icons | built, tested |
| Heard | built, tested |
| Proof pictures and clip | done: six states, flat and height, 10 s clip, text 200% and high contrast, before and after |

## Handoff

First session, 1 December 2026: task claimed.

20:58 UTC: `client/world/stealth_zones.gd` (ground: the shown guard's zones from `zones()`, cover marks from `cover()` in shown zones only, heard ripples held 1.5 s, other guards' thin cones) and `client/world/stealth_anchors.gd` (each guard's one chip: a three-step meter ring toward 200/600/1000, the state's icon, a heard pointer; a 0.3 s swell on a change of state, none under reduced motion). The corner-of-eye tiles go on the sight-edge mesh, so the overlay keeps exactly the seen tiles (world_tests' 21.12 check stays as it is). Hooks: request SM1-R1 in the status file.

21:08 UTC: `client/tests/stealth_shots_tests.gd` renders the proof stills from a real rehearsal (each of the six states the first tick a guard reaches it; a clip mode for frames). Round 2: the marker was too small at play size for the meter to read (about 30 px across); it is now 0.7 of a metre on screen, at least 38 px, lifted to clear the head. The audit set against main (6e09a943): heist_play's clear band 55.64%, every Q11 rating unchanged.

21:45 UTC: round 3. The mid and far zones keep more of the alarm's red and are a little stronger, and the line between zones is firmer. The proof set is in `docs/art/3d-quality/audit/3D3-SM1-stealth/` with a README that says how each picture was made: six states, flat and height (a RAISED island variant, since no guard on WorldTests' island sees its raised ground), the 10 s clip (a time-lapse of guard 0's 76 s from Unaware to Alerted and back), text 200% and high contrast, and before and after. The audit set is unchanged: heist_play band 55.64%, and Q11 the same as on main.

Line 9 (Density) by round: round 1 scored 1 (the marker was too small); round 2 scored 1–2 (it reads at play size, but mid and far zones looked beige); round 3 scored 2 (three distinct red bands, though the gain is modest).

## Tried and failed

Nothing yet.
