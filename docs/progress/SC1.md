# SC1: screen and markers

| Field | Value |
|---|---|
| Agent | SC1 |
| Branch | claude/3d-screen |
| Task | 3D1-SC1-screen (3D quality plan, phase 1, task 9) |
| Model | Opus 5.5, effort medium |
| Started | 2026-12-01T05:52:32Z |
| Status file | [status/SC1.json](status/SC1.json) |

## Deliverables

| Done when | Where | State |
|---|---|---|
| Clear world band on the heist at least 55% (Q1) | `heist_screen.gd` `_slim`, `_hand_fit`; `heist_hud.gd` loot caption; test `ScreenClearTests._band` | done: 0.553 in the shot at sneak, vault and alarm (main 0.391); the test reads 0.560 on its frame |
| Edge marker for a threat out of view (Q11) | `fx_anchors.gd` `edge_items`, `_draw_edges`; test `ScreenClearTests._edges` | done: one per guard and one for the Vault, inside the frame and off the plates; none while they stand in view |
| One marker per actor and per objective (Q6) | `fx_anchors.gd` `_draw_crew` | done for the crew (one chip each); see "What is still counted" |
| Every marker at least 80% visible, by the vault too (Q4) | measured | done: no marker under 0.8 at any moment (main had one at alarm) |
| Home: the island framed to fill the space between the panels | `universe_view.gd` `fit_between` (main) | already met on main; no change (below) |
| Text at 200% and high contrast still pass | measured | done: nothing clipped; 200% band 0.177 as main; high contrast 0.393 → 0.554 |
| No frozen contract changes; rules 1 to 7 | `owners.py diff` | done: every changed path is inside the task's files |

## Handoff

**Ready.** The heist screen leaves 55% of a phone's height as clear world, up from 39%. The kit's pieces are unchanged; only where they stand changed (D11). The pictures, the figures per round and the line-9 score are in [`docs/art/3d-quality/audit/screen/README.md`](../art/3d-quality/audit/screen/README.md).

**What changed on screen, at 100% text.** The hint reads under the law banner. Pause and gait stand as a narrow column at the left edge, over the tray. The hand's two orders stand side by side beside the crew, so the tray is no taller than the portraits. The tray's and the well's rims are thinner. The loot caption keeps one line. At 125% to 130% only the rims are thinner. Above 130% nothing changes. A guard or the Vault out of view gets an edge marker. Each crew member's marks (caret, health bar, bag bar, eye) touch as one chip.

**Line 9 (Density), the builder's score:** before 0, rounds 1 to 3 1, after 1. The open play area now reads as open. It stays at 1 because the island carries few made things and they are not grouped; this task can clear the space, not fill it. That is for tasks 5 and 6.

**Granted files: every changed line range** (against merge-base `3bc56915`, at the ready commit):

| File | Grant | Lines |
|---|---|---|
| `client/scripts/heist_screen.gd` | SC1-R2 | 424, 646-649, 686, 714-715, 846-910, 924-925 |
| `client/scripts/heist_hud.gd` | SC1-R2 | 188-189, 537, 539-541 |
| `client/world/fx_anchors.gd` | SC1-R2 | 85-86, 172-173, 205-305, 482-493, 497-498, 510-511, 513-514 |
| `client/tests/run.gd` | SC1-R3 | 619: `await ScreenClearTests.new(self, check).run()`, after the HeistFxTests line |

`client/scripts/heist_hand.gd`, `client/world/fx_skin.gd` and `client/world/universe_view.gd` (SC1-R1) were not changed.

**Home.** `UniverseView.fit_between` (called from `home.gd:509`) already frames the islands between the panels on main. In `universe_home.gd` the world spans rows 572 to 1673, and the panels leave rows about 530 to 1660. That is about 96% of the height between them and 86% of the width. So I changed nothing; `home_unchanged.jpg` shows it.

**Renders.** 3D1-M1-audit-set has not merged, so every picture uses the shots in `client/tests/shots/` (`screen_heist.gd` at its three moments, `universe_home.gd`). They go through `tools/render/mask.py` at 1080 by 2340. "Before" is main at `3bc56915`, from a worktree with the same settings.

**What is still counted, and is not this task's.**
- **Q6.** g0 shows two marks: the second is the pylon's school token, the pylon's own objective marker, given to g0 as its nearest actor. At alarm the alarm frame's hairlines, the VAULT plate and c2's 16-pixel mark add to the count. The Bloom petals in the `marks3d` pass count too; no file of this task draws them.
- **Q4 heads.** c1 at sneak (0.08) and g1 at alarm (0.67) are under 80%, the same as main. A roof and a hedge hide them, not a panel or a marker.

**Budget line: one figure is worse than main.** The heist's figures are the same as main at every moment: 85,446, 85,646 and 85,838 triangles (sneak, vault, alarm) and 70 draw calls. The frame's draw calls are 5 more (sneak 125 against 120), all in "other views", the panels. Moving the hint into the HUD's left column causes them. I measured it by turning each part of `_slim` off in turn. A z-index on the hint or a lighter stylebox did not win them back. It stays under the plan's budget of 150. If the lead wants the frame's draw calls no higher than main, the default is to keep the change: without it the hint's own row comes back over the world.

**Checks.**
- Focused: ScreenClearTests and HeistFxTests (FX=1) give 20 ok and 0 failures.
- Full checks and owners diff: see the status file's `precheck`. The owners diff says every changed path is inside the task's files.

**Code review** (order 8): see below.
