# SM1 stealth markers: progress

- Status: Green. The last push claims 3D3-SM1-stealth.
- Progress: 0 of 2 tasks merged; 0 items passed by the gate.
- Done: the zones, cover marks, meter, six icons and heard pointer are built, with 9 client tests (all pass headless).
- Next: the before and after pictures with the audit set; Q1, Q4, Q6 kept; the proof pictures and clip; three line-9 rounds.
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | State |
|---|---|
| Three zones from `zones()` | built, tested |
| Hiding places from `cover()` | built, tested |
| Meter on the guard's marker | built, tested |
| Six state icons | built, tested |
| Heard | built, tested |
| Proof pictures and clip | not started |

## Handoff

First session, 1 December 2026: task claimed.

20:58 UTC: `client/world/stealth_zones.gd` (ground: the shown guard's zones from `zones()`, cover marks from `cover()` in shown zones only, heard ripples held 1.5 s, other guards' thin cones) and `client/world/stealth_anchors.gd` (each guard's one chip: a three-step meter ring toward 200/600/1000, the state's icon, a heard pointer; a 0.3 s swell on a change of state, none under reduced motion). The corner-of-eye tiles go on the sight-edge mesh, so the overlay keeps exactly the seen tiles (world_tests' 21.12 check stays as it is). Hooks: request SM1-R1 in the status file.

## Tried and failed

Nothing yet.
