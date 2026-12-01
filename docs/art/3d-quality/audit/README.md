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
guards and loot every run), so the realm, the moment, the hour and the
camera are the whole of the settings; no random number is left to seed. The
frame is 1080 × 2340.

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
- **Seed: none.** Every world comes from those fixed fixtures; `audit.json`
  records each picture's settings.
- **The slice's kinds**, the building kinds seen in the `heist_*` and
  `realm_home` pictures, which later cards use by this name:

  | Kind | Seen in |
  |---|---|
  | Vault | every `heist_*` picture and `realm_home` |
  | Hearth | every `heist_*` picture and `realm_home` |
  | Star Well | `realm_home` |
  | Garden | `realm_home` |
  | Storehouse | `realm_home` |

  The same pictures also show the realm's other works, which are not
  building kinds: in the heist the wards static coil and lantern glare, the
  law pylon of Bloom and two guard posts; at home the ward thorn hedge and
  the laws Bloom and Slow Rivers. The universe fixture's Library is not
  placed, so it is not in the slice.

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
"Tolerances"), a Q3 share by more than three points, or a Q11 rating changes
word (mask.md: "the same word"). mask.md has no Q3 row: the three points
come from [`baseline.md`](../baseline.md), whose two runs moved
`screen_laws`' Q3 by 2 points, with one point of slack. The Q11 word is the
island rating `measure.json` records for `realm_home`, `universe_map` and
`builder`. The heist's Q11 figures (the chosen crew member, the nearest
guard, the guards, the vault, the island's edges) and the character's (its
share against `THIRD`) are not compared: mask.md warns that a rating near a
threshold (the island's edges, `THIRD`) can change word between runs, and
the blind review judges that framing on the pictures. The tolerance logic is tested
without a render by `python3 tools/render/test_audit.py`.

An art task is judged blind on its pairs by the lead's verifier (plan
section 8, steps 3 to 6); the mask figures and the `budget:` lines must not
get worse.

## Day 0

`day0/` holds the eight pictures and `audit.json` rendered from main at the
hash `audit.json` names, before any art task of phase 1 merged. They are the
"before" of every later comparison until a phase's own folder replaces them.
Since that hash, main has changed only documents and `CLAUDE.md`
(`git diff --stat 84d2dcf9 <main> -- . ':!docs'`), so day 0 stands for main
as it is when this task merged.

A second full run, rendered in another container from this task's branch,
agrees with `day0/` within the tolerances above
(`python3 tools/render/audit.py compare day0 <run>` exits 0), Q11 words
included.
