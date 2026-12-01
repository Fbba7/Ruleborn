# SC1: screen and markers

| Field | Value |
|---|---|
| Agent | SC1 |
| Branch | claude/3d-screen |
| Task | 3D1-SC1-screen (3D quality plan, phase 1, task 9) |
| Model | Opus 5.5, effort medium (first pass); effort high (resync, cycle 231) |
| Started | 2026-12-01T05:52:32Z |
| Status file | [status/SC1.json](status/SC1.json) |

## Deliverables

| Done when | Where | State |
|---|---|---|
| Clear world band on the heist at least 55% (Q1) | `heist_hud.gd` `slim_panels`, loot caption; `heist_hand.gd` `fit_tray`; test `ScreenClearTests._band` | done: 0.5564 in the shot at sneak, vault and alarm (main 0.391) |
| Edge marker for a threat out of view (Q11) | `fx_anchors.gd` `edge_items`, `_draw_edges`; test `ScreenClearTests._edges` | done: one per guard and one for the Vault, inside the frame and off the plates; none while they stand in view |
| One marker per actor and per objective (Q6) | `fx_anchors.gd` `_draw_crew` | done for the crew (one chip each); see "What is still counted" |
| Every marker at least 80% visible, by the vault too (Q4) | measured | done: no marker under 0.8 at any moment (main had one at alarm) |
| Realm home: the island fills the space between the header and the bottom keys, nothing cut | `stage_view.gd` `frame_whole`; `realm_screen.gd`; test `ScreenClearTests._realm` | done in the resync: Q11 cut → clear, band 0.4573 unchanged, 147 frame draw calls unchanged (below) |
| Text at 200% and high contrast still pass | measured | done: nothing clipped; 200% band 0.177 as main; high contrast 0.393 → 0.5573 |
| Budget no worse than main | `budget:` line of each shot | done in the resync: heist frame draw calls 120 / 119 / 122 (sneak, vault, alarm) and 121 in high contrast, equal to main; realm home 147, equal to main |
| No frozen contract changes; rules 1 to 7 | `owners.py diff` | done: every changed path is inside the task's files |

## Handoff

### Resync after the send-back of cycle 231 (verifier at c5a5f4bf)

**Ready again.** Both blocking items are done, with no exception asked.

1. **Realm home is framed whole** (95487fe). On main the realm screen framed the grid's corners, and the island's meadow and cliffs stood out past both sides (Q11 "cut"). `StageView.frame_whole` frames the island from where it is drawn: its outline is read from its own pieces (Meadow, Cliffs, Roots, Vines, Falls, Pools), and the camera fits that box to the width or to the open band between the header and the keys, whichever is tighter. `realm_screen.gd` turns it on, with `fill = 1.03`. The islets beside the island are left out, as the clouds are: in round 1 they set the width and the island shrank to a third of the screen. Figures on the audit set's `realm_home`, against day 0:

   | | Band | Strict band | Island pixels | Q11 | Frame draw calls |
   |---|---|---|---|---|---|
   | Before (main) | 0.4573 | 0.2162 | 1,035,956 | cut, left and right | 147 |
   | Round 1 | 0.4573 | 0.2419 | 296,984 | clear | 147 |
   | Round 2 | 0.4573 | 0.2735 | 586,736 | clear | 147 |
   | Round 3 (handed off) | 0.4573 | 0.2752 | 621,512 | clear | 147 |

   **Line 9 (Density) on realm home, the builder's score:** before 1, round 1 0, round 2 1, round 3 1. The island is whole and fills the width; it stays at 1 because it carries few made things (tasks 5 and 6). Pictures: `before_realm_home.jpg`, `round{1,2,3}_realm_home.jpg`.

2. **Heist frame draw calls equal main's** (d5db1f9): sneak 120 (main 120), vault 119, alarm 122, high contrast 121; world 70 draw calls and triangles unchanged. The cause of the 5 extra calls: an outlined Label draws two batches a line (outline glyphs and fill glyphs come from different textures). The hint wrapped to three lines in the laws' column (237 px wide, 487 wanted), so it cost six calls where main's one line costs two. With the hint hidden, main and this branch both give 118, so the slim layout itself costs nothing. The hint now stands on one line under the laws and the clock: a `HintRoom` is kept for it under the alarm in the clock's column, and the hint (in a `HintHolder` drawn after the HUD's plates) is laid over that room and widened left over the laws' foot. The band rose from 0.553 to 0.5564; Q11 is clear and no marker is under 80% at any moment. Re-rendered pictures: `after_heist_*`, `compare_heist_sneak*.jpg`.

**SC1-R4** (fx_anchors' chrome count 34 → 38 in `budgets.json`) is granted; the lead writes it at the merge. So `check_screens` is expected to fail only on that line (see Checks).

**Code review (resync)** (order 8, `requesting-code-review`). A reviewer subagent read the resync's diff against the send-back. Its findings and what I did (6fd9ce6):
1. *Important:* with laws carrying chips the laws' column grew, and the hint, laid at the room's top, stood over the law chips. Fixed: the hint stands at the room's top or under the laws' foot, whichever is lower, and the room grows by the difference. Test `ScreenClearTests._hint_clear`: three laws with chips, the hint clear of the laws, the clock, the alarm and the loot.
2. *Important:* the hint followed only the room, so a rebuilt loot panel (which moves the holder) left it behind. Fixed: it also follows the holder, the laws (size and visibility) and its own size. `_hint_clear` rebuilds the loot and checks again.
3. *Minor:* `_realm` checked one turn. It now checks all four quarter turns.
4. *Minor:* the outline cache was keyed on the statics' child count. It is now keyed on the pieces themselves (their count and instance ids).
5. *Minor:* the hint's size was set before the first layout. It is now set by the deferred follow, after layout.
6. *Minor, not done:* adding `PoolStones` to `OUTLINE`. They sit inside the pools' box, so the frame does not change.
7. *Minor, not done:* the empty holder's gap in its column; it draws nothing and moves nothing on screen.

At the shot the layout is unchanged by these fixes: the HUD still ends at y 530, so the band stays 0.5564; frame draw calls 120 / 119 / 122 / 121, equal to main. Focused tests: 0 failures; gdlint clean; `owners.py diff`: OK.

**Checks (resync).** Full checks: the status file's `precheck`, at 6fd9ce6. It failed on `check_screens` only: `RISE client/world/fx_anchors.gd: 38 draw (recorded 34)`, SC1-R4's line, which the lead writes at the merge. The runner stops at its first failure, so I also ran the full checks on a local-only commit: the same code plus that one raise (f33b00db, not pushed). It gave "All checks passed" (12:57 UTC).

**Ready at 6fd9ce6.**

### First pass


**Ready.** The heist screen leaves 55% of a phone's height as clear world, up from 39%. The kit's pieces are unchanged; only where they stand changed (D11). The pictures, the figures per round and the line-9 score are in [`docs/art/3d-quality/audit/screen/README.md`](../art/3d-quality/audit/screen/README.md).

**What changed on screen, at 100% text.** The hint reads under the law banner. Pause and gait stand as a narrow column at the left edge, over the tray. The hand's two orders stand side by side beside the crew, so the tray is no taller than the portraits. The tray's and the well's rims are thinner. The loot caption keeps one line. At 125% to 130% only the rims are thinner. Above 130% nothing changes. A guard or the Vault out of view gets an edge marker. Each crew member's marks (caret, health bar, bag bar, eye) touch as one chip.

**Line 9 (Density), the builder's score:** before 0, rounds 1 to 3 1, after 1. The open play area now reads as open. It stays at 1 because the island carries few made things and they are not grouped; this task can clear the space, not fill it. That is for tasks 5 and 6.

**Granted files: every changed line range** (against main `fbacea68`, merged at e661819):

| File | Grant | Lines |
|---|---|---|
| `client/scripts/heist_screen.gd` | SC1-R2 | 388 (gait hidden while choosing), 644 and 681 (rims), 709 (the call to `hud.slim_panels`), 738 (gait and pause among the panels markers keep off), 853 (Cast's least width); one blank line inside `_build` removed (was 603), to keep the file at 1000 lines |
| `client/scripts/heist_hud.gd` | SC1-R2 | 169-243 (`slim_panels`, the layout moved out of the screen; since the resync, the hint's room and holder, kept under the laws), 263-264, 278-279 (the caption's shrink stops at 13 points), 613, 615-617 (loot caption on one line) |
| `client/scripts/heist_hand.gd` | SC1-R2 | 38-40 (`tray`), 132-165 (the call to `fit_tray`, `cast_least`, `fit_tray`) |
| `client/world/fx_anchors.gd` | SC1-R2 | 75-76, 172-173, 205-307, 484-495, 499-500, 512-513, 515-516 (one line removed after 510) |
| `client/world/stage_view.gd` | resync (cycle 231) | 16-20 (`OUTLINE`), 29-33 (`frame_whole`), 48-52, 127-138, 141 (one line removed after 143), 148-223 (`_drawn_box`, `_read_outline`, `outline_pieces`) |
| `client/scripts/realm_screen.gd` | resync (cycle 231) | 55-58 (`frame_whole = true`, `fill = 1.03`) |
| `client/tests/run.gd` | SC1-R3 | 618: `await ScreenClearTests.new(self, check).run()`, in place of HeistFxTests' line |

`client/world/fx_skin.gd` and `client/world/universe_view.gd` (SC1-R1) were not changed. WM1's vault-node lines in `world_view.gd` were not touched.

**Home (first pass).** The universe home (`universe_home.gd`) was already framed between its panels, so the first pass changed nothing there. The verifier's item was the *realm* home (`realm_home`), done in the resync above.

**Renders.** 3D1-M1-audit-set has not merged, so every picture uses the shots in `client/tests/shots/` (`screen_heist.gd` at its three moments, `universe_home.gd`). They go through `tools/render/mask.py` at 1080 by 2340. "Before" is main at `3bc56915`, from a worktree with the same settings.

**What is still counted, and is not this task's.**
- **Q6.** g0 shows two marks: the second is the pylon's school token, the pylon's own objective marker, given to g0 as its nearest actor. At alarm the alarm frame's hairlines, the VAULT plate and c2's 16-pixel mark add to the count. The Bloom petals in the `marks3d` pass count too; no file of this task draws them.
- **Q4 heads.** c1 at sneak (0.08) and g1 at alarm (0.67) are under 80%, the same as main. A roof and a hedge hide them, not a panel or a marker.

**Budget line (first pass).** The first pass left the heist's frame draw calls 5 above main (125 against 120 at sneak). The resync brought them back to main's (above).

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
