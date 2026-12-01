# The audit set

The eight fixed pictures of [`plan.md`](../plan.md), section 8, rendered by
`tools/render/audit.py` (3D1-M1-audit-set). Every art task ships the pictures
it touches rendered before and after, at these settings.

| Picture | Shot and settings | What it is for |
|---|---|---|
| `heist_play` | `screen_heist.gd`, `MOMENT=sneak ZOOM=1 HOUR=12` | The picture the player sees (15 tiles, panels shown) |
| `heist_world` | the same with `HIDE=pause_button,hud,actions_band,hand,crew_node` | The world alone |
| `heist_close` | `ZOOM=2` (7 tiles), panels hidden | Finish up close |
| `heist_dusk` | `HOUR=19`, panels hidden | Light, windows, lamps |
| `realm_home` | `screen_realm.gd` | Composition and density |
| `universe_map` | `universe_screens.gd`, `SCREEN=map` | F12 |
| `character` | `screen_character.gd`, `ID=5 TAB=0` | F8 |
| `builder` | `screen_builder.gd` | Framing on a realm screen |

The shots build their worlds from fixed fixtures (the same realm, crew,
guards and loot every run) and fixed seeds (below), so the realm, the moment,
the hour and the camera are the whole of the settings. The frame is
1080 × 2340.

## The slice

The realm, hour and buildings that phase 1's "slice"
([`phase1-tasks.md`](../phase1-tasks.md), "The slice") finishes first.

- **Realm: the Heart, level 3.** It is the realm `screen_heist` shows: the
  heist's island is `WorldTests.island()` (`client/tests/world_tests.gd`, a
  level 3 island), and `screen_heist` leaves the world view's realm at its
  default, `heart`. The home picture is the same realm seen at home:
  `StageFixtures.island()` (`client/tests/shots/stage_fixtures.gd`), a level 3
  Heart.
- **Hour: noon (12:00).** `heist_dusk` is the same moment at 19:00, the hour
  the palette names dusk.
- **Seed: "1".** The heist is played on the offline heist's seed,
  `HeistController.SEED` (`client/features/heist/heist_controller.gd`), which
  `screen_heist` passes to the screen; the realm view's own replay runs on
  `StageRealm.SEED` (`client/world/stage_realm.gd`), also "1". Both are
  constants, so every run is the same; `audit.json` records each picture's
  settings.
- **The slice's kinds**, the building kinds (of the 17 in
  `content/buildings.json`) seen in the `heist_*` and `realm_home` pictures,
  which later cards use by this name:

  | Kind | In the heist pictures | In `realm_home` |
  |---|---|---|
  | Vault | 1 | 1 |
  | Hearth | 1 | 1 |
  | Ward | 2 (static coil, lantern glare) | 3 (static coil, lantern glare, thorn hedge) |
  | Guardian Post | 2 | 2 |
  | Law Pylon | 1 (Bloom) | 2 (Bloom, Slow Rivers) |
  | Star Well | | 1 |
  | Garden | | 1 |
  | Storehouse | | 1 |

  The Vault, the wards, the guard posts and the law pylons are written by
  their own lists in the island, not by its buildings list
  (`sim/src/island.rs`), but they are building kinds all the same. The
  universe fixture's Library is not placed, so it is not in the slice. In
  `StageFixtures.island()` the thorn hedge ward at (10, 7) is placed on the
  Storehouse's 2 × 2 footprint at (9, 6), and placing it clears that tile, so
  the island's own buildings list loses the Storehouse; `realm_home` still
  draws it from the realm's list, under the ward. A task on the Storehouse
  should know that the two overlap there.

### Render one picture alone

```
python3 tools/render/audit.py /tmp/one --only heist_play
```

Any of the eight names works, and a comma-separated list renders several.

## Render before and after

In a fresh container, set up the tools (`docs/guides/agent-brief.md`,
"Starting a session") and run `bash client/build.sh`. Then:

```
git checkout <main-at-the-start>      # the before: main where your task started
python3 tools/render/audit.py /tmp/audit_before
git checkout <your-branch>            # the after
python3 tools/render/audit.py /tmp/audit_after
python3 tools/render/audit.py compare /tmp/audit_before /tmp/audit_after   # exit 1 if figures moved
```

Each folder holds `<picture>.png` for the eight pictures and `audit.json`:
the settings, the commit it was rendered from (`main`), each picture's
`budget:` line and its figures (Q1 band and panels, figure heights, Q3
shares). `--only heist_play,builder` renders some; `--jobs 2` is the
default; `--no-render` rebuilds `audit.json` from the folders already there.
Copy the pictures your task touches into your task's folder under
`docs/art/3d-quality/audit/<task>/` (the plan's step 2). `compare` is also
how the figures of two runs on the same main are checked: it fails when a
`budget:` line differs, a Q1 figure moves by more than one point, a figure's
height by more than 8% (both from `docs/art/3d-quality/mask.md`,
"Tolerances"), a Q3 share by more than three points, or any Q11 rating
changes word (mask.md: "the same word"). mask.md has no Q3 row: the three
points come from [`baseline.md`](../baseline.md), whose two runs moved
`screen_laws`' Q3 by 2 points, with one point of slack. The Q11 words are
every rating `measure.json` records: the island on `realm_home`,
`universe_map` and `builder`, the character on `character` (each character
when a group has none chosen), and on the heist
pictures the chosen crew member, the nearest guard, each guard and the vault
(`target`). mask.md warns that a rating near a threshold (the island's
edges, `THIRD`) can change word between runs, so a changed word is a reason
to look at the two pictures, not by itself proof that the art moved.
The tolerance logic is tested
without a render by `python3 tools/render/test_audit.py`.

An art task is judged blind on its pairs by the lead's verifier (plan
section 8, steps 3 to 6); the mask figures and the `budget:` lines must not
get worse.

## Day 0

`day0/` holds the eight pictures and `audit.json` rendered from main at the
hash `audit.json` names (`main`, 3bc56915), before any art task of phase 1
merged. They are the "before" of every later comparison until a phase's own
folder replaces them. The render ran on this task's branch (`head`) merged
with that main, whose files outside `docs/` differ from main's only by the
audit tool itself and one draw-call print in `universe_screens.gd`
(`git diff --stat 3bc56915 <head> -- . ':!docs'`).

Two full runs in the same container (llvmpipe), rendered from this task's
branch, agree within the tolerances above, Q11 words included:
`python3 tools/render/audit.py compare day0 <the other run>` exits 0. Every
`budget:` line is the same in both, and so is each Q11 word (the heist's
`g0` reads "off" at `heist_close`, where the closer camera leaves that guard
out of the frame, in both runs).
