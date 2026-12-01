# 3D1-SC1-screen: the heist screen's clear world, round by round

Task 9 of phase 1 (plan L8, D11: layout only, the kit's pieces unchanged). Scored on line 9 of the scoring sheet ([`../../reference/README.md`](../../reference/README.md)), Density: "Many made things, grouped, with the open play area still clear".

**How these were made.** Every picture is the heist shot `client/tests/shots/screen_heist.gd` through `tools/render/mask.py`, on a 1080 by 2340 frame, at the shot's own moments (`MOMENT=sneak|vault|alarm`; `TEXT=200` for 200% text; `CONTRAST=1` for high contrast). The audit set of 3D1-M1-audit-set has not merged, so the shots in `client/tests/shots/` were used. "Before" is main at the branch's merge-base (`3bc56915`), rendered from a worktree with the same settings and the same binary. The JPGs are at half size (540 by 1170), quality 85, apart from the `*_full.jpg` pair. The realm home picture is the audit set's `realm_home` (`client/tests/shots/screen_realm.gd`, `python3 tools/render/audit.py OUT --only realm_home`), before from the same main worktree.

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
| `before_realm_home.jpg` | Realm home on main: the island cut at the left and right edges |
| `round1_realm_home.jpg`, `round2_realm_home.jpg`, `round3_realm_home.jpg` | Realm home, the three framing rounds (round 3 is the handed-off one) |

## The measured figures (tools/render/measure.py)

| Round | Q1 clear band | Q4 markers under 80% | Q11 edge | 2D marks per actor at sneak (crew c0/c1/c2, guards g0/g1) | What changed |
|---|---|---|---|---|---|
| Before | 0.391 | 1 at alarm (under a panel) | the Vault "under panel" at alarm | 1 / 2 / 1, 2 / 1 | |
| Round 1 | 0.543 | 0 | clear | 1 / 2 / 1, 2 / 1 | Hint moved under the law banner (since the resync, under the laws and the clock); pause and gait a narrow column at the left edge; hand's two orders side by side beside the crew; slimmer tray and well rims; edge markers (Q11) |
| Round 2 | 0.553 sneak, 0.545 vault/alarm | 0 | clear | 1 / 2 / 1, 2 / 1 | Loot caption on one line at 100% text; thinner hint leather |
| Round 3 | 0.553 at all three | 0 | clear | 1 / 1 / 1, 2 / 1 | Each crew member's marks drawn as one chip: the caret on the bar, the bag bar touching the health bar, the eye against the bar |
| After (main merged) | 0.553 at all three | 0 | clear | 1 / 1 / 1, 2 / 1 | none (re-render of the handed-off commit) |
| After (hint fix, resync) | 0.5564 at all three | 0 | clear | 1 / 1 / 1, 2 / 1 | The tip on one line under the laws and the clock, widened left over the laws' foot; the HUD ends at y 530 |

- **200% text:** band 0.177 before and after (the hand stands over the crew there, as on main); nothing clipped.
- **High contrast:** band 0.393 before, 0.5573 after; nothing clipped; the hint stands on one line under the laws and the clock.
- **Heads under 80% (Q4's heads, not markers):** c1 at sneak 0.08 and g1 at alarm 0.67, the same on main. Both are hidden by the world's own pieces (a roof, a hedge), not by a panel or a marker.
- **Q6 "extras" still counted:** g0's second mark is the pylon's school token. It goes to g0, the nearest actor, but it is the pylon's own objective marker. At alarm, the alarm frame's hairlines, the VAULT plate and c2's 16-pixel mark add to the count. The Bloom petals of the `marks3d` pass are counted too; no file of this task draws them.
- **Budget line (heist):** the same triangles and world draw calls as main at each moment: 85,446 / 85,646 / 85,838 triangles and 70 draw calls (sneak / vault / alarm). The frame's draw calls now equal main's at every moment: 120 at sneak, 119 at vault, 122 at alarm, 121 in high contrast. Until the resync they were 5 more: the hint wrapped to three lines in the laws' column, and its outlined words draw two batches a line (the outline glyphs and the fill glyphs come from different textures). On one line in a wider room it costs two, as on main. With the hint hidden, main and this branch both give 118, so the slim layout itself costs nothing.

## Line 9, Density, round by round (the builder's own score)

| Round | Score | Why |
|---|---|---|
| Before | 0 | Panels take 61% of the height. The open play area is a strip. |
| Round 1 | 1 | The island's middle and near edge show whole between the panels. The open ground reads as open, but the made things on it are few and spread out. |
| Round 2 | 1 | As round 1, a few more rows of world. |
| Round 3 | 1 | As round 2. The crew's marks no longer stack, so the ground round the figures reads cleaner. |
| After | 1 | As round 3. |

**What keeps it at 1, not 2.** This task can only clear the play area. It cannot add made things to the island. The island carries few objects (one house, a hedge, a pylon, a few stones and trees), and they are not grouped. A 2 needs tasks 5 and 6 (buildings and props, composition) to fill and group the island. With the clear band at 55%, the space for them is there.

## Realm home (the resync's item 1)

The send-back asked that the island fill the space between the header and the bottom keys, with nothing cut. On main the realm screen framed the grid's corners: the island's meadow and cliffs stood out past the left and right edges (Q11 "cut").

**Method.** `StageView.frame_whole` (client/world/stage_view.gd) frames the island from where it is drawn, not from the grid. It reads the island's outline from its own pieces (`OUTLINE`: Meadow, Cliffs, Roots, Vines, Falls, Pools). Round each of 180 bearings it keeps the vertices that can stand furthest out on screen at the home pitch. The camera then fits that box to the width or to the open band, whichever is tighter, centred in it. `realm_screen.gd` turns it on with `fill = 1.03`, which leaves 1.5% each side. The islets beside the island are left out, as the clouds are: they are sky dressing.

| Round | Q1 band | Strict band | Island pixels | Q11 edges | Frame draw calls | What changed |
|---|---|---|---|---|---|---|
| Before (main) | 0.4573 | 0.2162 | 1,035,956 | cut, left and right | 147 (76 + 71) | |
| Round 1 | 0.4573 | 0.2419 | 296,984 | clear | 147 | Framed whole, with every static piece in the outline: the islets set the width and the island shrank to a third of the screen |
| Round 2 | 0.4573 | 0.2735 | 586,736 | clear | 147 | Only the island's own pieces in the outline; the islets are left to the sky |
| Round 3 | 0.4573 | 0.2752 | 621,512 | clear | 147 | The outline kept where it can stand furthest out on screen, and the margin cut to 1.03 |

Q1's band is the header-and-keys band, so it does not move. The figures are no worse than day 0: band 0.4573 unchanged, Q11 from cut to clear, 147 frame draw calls unchanged.

**Line 9, Density, on realm home (the builder's own score):**

| Round | Score | Why |
|---|---|---|
| Before | 1 | The made things show large, but the island is cut at both sides and its near edge runs under the keys. |
| Round 1 | 0 | Whole, but small: the buildings are specks in a sky that takes most of the open band. |
| Round 2 | 1 | The island fills most of the width, whole, with its falls and pools inside the frame. |
| Round 3 | 1 | As round 2, a little larger. The houses group round the middle, but they are few, so it stays at 1. |

What keeps it at 1 is the same as on the heist: the island carries few made things. Filling and grouping it is tasks 5 and 6.
