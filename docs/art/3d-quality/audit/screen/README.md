# 3D1-SC1-screen: the heist screen's clear world, round by round

Task 9 of phase 1 (plan L8, D11: layout only, the kit's pieces unchanged). Scored on line 9 of the scoring sheet ([`../../reference/README.md`](../../reference/README.md)), Density: "Many made things, grouped, with the open play area still clear".

**How these were made.** Every picture is the heist shot `client/tests/shots/screen_heist.gd` through `tools/render/mask.py`, on a 1080 by 2340 frame, at the shot's own moments (`MOMENT=sneak|vault|alarm`; `TEXT=200` for 200% text; `CONTRAST=1` for high contrast). The audit set of 3D1-M1-audit-set has not merged, so the shots in `client/tests/shots/` were used. "Before" is main at the branch's merge-base (`3bc56915`), rendered from a worktree with the same settings and the same binary. The JPGs are at half size (540 by 1170), quality 85, apart from the `*_full.jpg` pair. The home picture is `client/tests/shots/universe_home.gd`.

## The files

| File | What |
|---|---|
| `compare_heist_sneak.jpg` | Before (left) and after (right), 100% text, the sneak moment |
| `compare_heist_sneak_t200.jpg`, `compare_heist_sneak_hc.jpg` | The same at 200% text and in high contrast |
| `before_heist_{sneak,vault,alarm}.jpg` | Main |
| `round1_*`, `round2_*`, `round3_*` | The three look-and-revise rounds |
| `after_heist_{sneak,vault,alarm}.jpg` | The handed-off commit, after main was merged |
| `{before,after}_heist_sneak_{t200,hc}.jpg` | 200% text, high contrast |
| `{before,after}_heist_sneak_full.jpg` | Full size, for the close zoom |
| `home_unchanged.jpg` | Home: already framed between the panels; not changed |

## The measured figures (tools/render/measure.py)

| Round | Q1 clear band | Q4 markers under 80% | Q11 edge | 2D marks per actor at sneak (crew c0/c1/c2, guards g0/g1) | What changed |
|---|---|---|---|---|---|
| Before | 0.391 | 1 at alarm (under a panel) | the Vault "under panel" at alarm | 1 / 2 / 1, 2 / 1 | |
| Round 1 | 0.543 | 0 | clear | 1 / 2 / 1, 2 / 1 | Hint moved under the law banner; pause and gait a narrow column at the left edge; hand's two orders side by side beside the crew; slimmer tray and well rims; edge markers (Q11) |
| Round 2 | 0.553 sneak, 0.545 vault/alarm | 0 | clear | 1 / 2 / 1, 2 / 1 | Loot caption on one line at 100% text; thinner hint leather |
| Round 3 | 0.553 at all three | 0 | clear | 1 / 1 / 1, 2 / 1 | Each crew member's marks drawn as one chip: the caret on the bar, the bag bar touching the health bar, the eye against the bar |
| After (main merged) | 0.553 at all three | 0 | clear | 1 / 1 / 1, 2 / 1 | none (re-render of the handed-off commit) |

- **200% text:** band 0.177 before and after (the hand stands over the crew there, as on main); nothing clipped.
- **High contrast:** band 0.393 before, 0.554 after; nothing clipped; the hint wraps to three lines in its slot.
- **Heads under 80% (Q4's heads, not markers):** c1 at sneak 0.08 and g1 at alarm 0.67, the same on main. Both are hidden by the world's own pieces (a roof, a hedge), not by a panel or a marker.
- **Q6 "extras" still counted:** g0's second mark is the pylon's school token. It goes to g0, the nearest actor, but it is the pylon's own objective marker. At alarm, the alarm frame's hairlines, the VAULT plate and c2's 16-pixel mark add to the count. The Bloom petals of the `marks3d` pass are counted too; no file of this task draws them.
- **Budget line (heist):** the same triangles and world draw calls as main at each moment: 85,446 / 85,646 / 85,838 triangles and 70 draw calls (sneak / vault / alarm). The frame's draw calls are 5 more (125 against 120 at sneak), all in "other views" (the panels). Moving the hint into the HUD's left column costs them; a z-index or a lighter stylebox did not win them back. That is under the budget of 150, but it is worse than main, and the handoff says so.

## Line 9, Density, round by round (the builder's own score)

| Round | Score | Why |
|---|---|---|
| Before | 0 | Panels take 61% of the height. The open play area is a strip. |
| Round 1 | 1 | The island's middle and near edge show whole between the panels. The open ground reads as open, but the made things on it are few and spread out. |
| Round 2 | 1 | As round 1, a few more rows of world. |
| Round 3 | 1 | As round 2. The crew's marks no longer stack, so the ground round the figures reads cleaner. |
| After | 1 | As round 3. |

**What keeps it at 1, not 2.** This task can only clear the play area. It cannot add made things to the island. The island carries few objects (one house, a hedge, a pylon, a few stones and trees), and they are not grouped. A 2 needs tasks 5 and 6 (buildings and props, composition) to fill and group the island. With the clear band at 55%, the space for them is there.
