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
height by more than 8%, or a Q3 share by more than three points (the
tolerances of `docs/art/3d-quality/mask.md`, "Tolerances"). The tolerance
logic is tested without a render by `python3 tools/render/test_audit.py`.

An art task is judged blind on its pairs by the lead's verifier (plan
section 8, steps 3 to 6); the mask figures and the `budget:` lines must not
get worse.

## Day 0

`day0/` holds the eight pictures and `audit.json` rendered from main at the
hash `audit.json` names, before any art task of phase 1 merged. They are the
"before" of every later comparison until a phase's own folder replaces them.
