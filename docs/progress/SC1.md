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
| Clear world band on the heist at least 55% (Q1) | `heist_hud.gd` `slim_panels`, loot caption; `heist_hand.gd` `fit_tray`; test `ScreenClearTests._band` | done: 0.553 in the shot at sneak, vault and alarm (main 0.391); the test reads 0.560 on its frame |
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

**Granted files: every changed line range** (against main `6026c424`; main `ee17c087`, docs only, is merged too, at the ready commit):

| File | Grant | Lines |
|---|---|---|
| `client/scripts/heist_screen.gd` | SC1-R2 | 388 (gait hidden while choosing), 644 and 681 (rims), 709 (the call to `hud.slim_panels`), 738 (gait and pause among the panels markers keep off), 853 (Cast's least width); one blank line inside `_build` removed (was 603), to keep the file at 1000 lines |
| `client/scripts/heist_hud.gd` | SC1-R2 | 169-207 (`slim_panels`, the layout moved out of the screen), 227-228, 242-243 (the caption's shrink stops at 13 points), 577, 579-581 (loot caption on one line) |
| `client/scripts/heist_hand.gd` | SC1-R2 | 38-40 (`tray`), 132 (the call to `fit_tray`), 133-165 (`cast_least`, `fit_tray`) |
| `client/world/fx_anchors.gd` | SC1-R2 | 75-76, 172-173, 205-307, 484-495, 499-500, 510-516 |
| `client/tests/run.gd` | SC1-R3 | 618: `await ScreenClearTests.new(self, check).run()`, in place of HeistFxTests' line |

**run.gd's one line (M72).** run.gd stays at 1000 lines. As the lead's M72 asks (WM1-R3's pattern), ScreenClearTests takes HeistFxTests' line, and `ScreenClearTests.run()` runs HeistFxTests first. No line is added.

`client/world/fx_skin.gd` and `client/world/universe_view.gd` (SC1-R1) were not changed.

**Home.** `UniverseView.fit_between` (called from `home.gd:509`) already frames the islands between the panels on main. In `universe_home.gd` the world spans rows 572 to 1673, and the panels leave rows about 530 to 1660. That is about 96% of the height between them and 86% of the width. So I changed nothing; `home_unchanged.jpg` shows it.

**Renders.** 3D1-M1-audit-set has not merged, so every picture uses the shots in `client/tests/shots/` (`screen_heist.gd` at its three moments, `universe_home.gd`). They go through `tools/render/mask.py` at 1080 by 2340. "Before" is main at `3bc56915`, from a worktree with the same settings.

**What is still counted, and is not this task's.**
- **Q6.** g0 shows two marks: the second is the pylon's school token, the pylon's own objective marker, given to g0 as its nearest actor. At alarm the alarm frame's hairlines, the VAULT plate and c2's 16-pixel mark add to the count. The Bloom petals in the `marks3d` pass count too; no file of this task draws them.
- **Q4 heads.** c1 at sneak (0.08) and g1 at alarm (0.67) are under 80%, the same as main. A roof and a hedge hide them, not a panel or a marker.

**Budget line: one figure is worse than main.** The heist's figures are the same as main at every moment: 85,446, 85,646 and 85,838 triangles (sneak, vault, alarm) and 70 draw calls. The frame's draw calls are 5 more (sneak 125 against 120), all in "other views", the panels. Moving the hint into the HUD's left column causes them. I measured it by turning each part of `_slim` off in turn. A z-index on the hint or a lighter stylebox did not win them back. It stays under the plan's budget of 150. If the lead wants the frame's draw calls no higher than main, the default is to keep the change: without it the hint's own row comes back over the world.

**Checks.**
- Focused: ScreenClearTests, with the HeistFxTests it runs, gives 23 ok and 0 failures.
- gdlint on every changed file: no problems.
- Re-rendered after the review's fixes: band 0.553 at sneak, vault and alarm, 0.554 in high contrast, 0.177 at 200%; Q11 clear; triangles and draw calls the same as before the fixes.
- Full checks: the status file's `precheck`, at the ready commit. The first run, on 202c93ef, failed one test: "no text on any screen is smaller than 13 points (§21.8)", with the loot caption at 33 px. That was in Portuguese, on run.gd's 9:16 window. The one-line shrink now also acts at 100% text, and its 80% floor fell under 13 points there. The fix stops the shrink at 13 points. The new test `ScreenClearTests._small` mounts the screen as run.gd's check does; it failed without the fix and passes with it. Re-rendered after the fix: band 0.553 at sneak and alarm, with triangles and draw calls the same.
- The second run, on 7faf16ec, failed one check only: `check_screens` reports `RISE client/world/fx_anchors.gd: 38 draw (recorded 34)`. The four lines are the Q11 edge markers in `_draw_edge_marks` (298-301): an ink-outlined wedge that points at the target and an ink-ringed chip. No kit component draws a marker pinned to the frame's edge. Folding them into `_pip` would change the chip's size and the off-plate boxes the tests check. **Request SC1-R4** asks the lead to raise the file's draw count from 34 to 38 in `tools/ui_bake/budgets.json`, logged in "raises" (that file is not mine). The default, as for S1-R39 (M53): the lead writes it at the merge. So this task is ready with `check_screens` failing only on that line. The ready commit is c5a5f4bf. The runner stops at its first failure, so I also ran the full checks on a local-only commit: the same code plus that one raise (97c8b7de, not pushed). It gave "All checks passed". Main's 91bb79a2 (`lead.json` only) was merged after the run.
- `owners.py diff 3D1-SC1-screen`: every changed path is inside its files.

**Code review** (order 8, `requesting-code-review`). A reviewer subagent read the diff against the card. Its findings and what I did:
1. *Important:* the gait showed over the landing picker. Fixed: it hides while choosing, as the hint does. Test `_picker`.
2. *Important:* edge chips could sit under the gait and pause, which now stand over the world. Fixed: both are among the panels the markers keep off. Test `_ring` (16 directions, 2 distances).
3. *Important:* the hand's side-by-side flip also acted at 101% to 130% text. Fixed: it acts only in the slim layout (100% and under), which sets the hand's `tray`. `_band` checks the hand stays one over the other at 125%.
4. *Important:* on a short frame the markers' room could take a negative size. Fixed: it shrinks to its middle.
5. *Minor:* a chip slid along the edge was not re-checked against the panels. Fixed.
6. *Minor:* the layout reads `Settings` once, when the screen is built, so a text size changed mid-heist needs the screen rebuilt. That is how main's layout reads it too; not changed.
7. *Minor:* the loot caption at 80% text. Rendered at sneak with `TEXT=80`: "Load to 100%" stays on one line, not clipped (band 0.599 there).
8. *Minor:* the tests were thin. `_edges` now checks each standing guard has exactly one marker; `_ring` and `_picker` added.
9. *Minor:* a hand alignment line did nothing. Removed.

The slim layout moved from `heist_screen.gd` into `HeistHud.slim_panels` and `HeistHand.fit_tray`, so the screen file stays at gdlint's 1000 lines. Nothing it does changed.
