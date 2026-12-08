# WM1 world models: progress

- Status: Working on 3D1-WM1-buildings (task 5): every kind built, vault at round 10, ready waits for LL1-light on main (D25); see the handoff.
- Earlier: 3D1-WM1-hero-piece: merged at cec2fbe6 (ready at 721a48de); four render-look-revise rounds, scored 13 of 14 (18.6 of 20) by my own reading; full checks green.
- Progress: 1 of 1 tasks merged; the hero piece is built, scored and pictured.
- Done: the vault is sculpted in code, painted with its light baked in, exported at two levels, and loaded in the heist and at home through WorldView; its ground piece is drawn without a shadow map; both questions are answered below.
- Next: none for this session (one task per session). The lead merged the task in cycle 231 (part 3), after the verifier passed it (blind gain clear at play, large at close) and the full checks on 674e9a75; WM1-R2's export test is in `tools/check_all.sh`. The dome's three tones (line 2) are left to 3D1-WM1-buildings, below.
- Blocked by: none. 3D1-M1-audit-set and day 0 are on main (8271d911), as the brief's order asks.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-WM1-hero-piece | 16 | merged at cec2fbe6 | `docs/art/3d-quality/audit/hero/round1` to `round4`; handoff below |
| 3D1-WM1-buildings | | in progress (vault round 10 at c1d2104f) | `docs/art/3d-quality/audit/buildings/`; handoff below |

## Handoff

### 3D1-WM1-buildings (task 5): work in progress

- **Stopped here (2026-12-02T11:05:01Z, the owner's stop of 2 December, order 1):** the branch is at the head pushed with this note; nothing unpushed. Round 14 (28fb14a9, full checks PASS) meets D29: at FULL the vault covers 1.50x the hearth, 2.00x the garden and 1.29x the storehouse (as wide as the heist test's 3.0 m allows). Main with 3D3-SM1-orders is merged in (f150af61; client tests 548 ok, 25 server-bound not ok, after a `--import` pass for the new StealthTests class). The task is not ready: it waits for 3D1-LL1-light on main (D25), then the steps under "Before ready" below (merge main keeping LL1-light's, SM1-stealth's and SM1-orders' lines and both sets of world tests, WM1-R8 with WM1-R9, final pictures, blind re-score with grounding, route check, shared 60k triangles with KT1-props, full checks). A session resuming starts there.
- Where the work stands (07:15Z): every kind is built and committed. The vault is at round 14, D28's growth under WM1-R11's default, pushed after round 10 (c1d2104f). Rounds 12 (a heavy door surround) and 13 (bolder door hardware) were tried and rejected (`round12_rejected/notes.md`, `round13_rejected/notes.md`). The branch's work is done until LL1-light is on main: then the steps under "Before ready" below. A session picking this up starts there; a further vault round (heavier door, tile-edge chips, rim slivers, bevelled rib ends) is optional.
- Built so far: the storehouse, garden, star well, guardian post, life pylon, static coil ward and lantern glare ward, each with three or more rounds under `docs/art/3d-quality/audit/buildings/`.
- The first building (the hearth): its pictures are in `docs/art/3d-quality/audit/buildings/round1` to `round3` (heist level, with `round3/notes.md`); the other kinds have their own folders beside them.
- The vault (D20): rounds 5, 6 and 7 are in `audit/buildings/vault/round5` to `round7`, each with play and close pictures, their gray versions, a before picture and notes. Round 7 (7fdf3a69) fixed the orange fringe on the gold ribs: it came from DXT1 VRAM compression at import, not from the bake. Every texture under `client/art/world/` now imports at high quality (BPTC on desktop, ASTC on phones) with "detect 3D" off. That costs about 0.35 MB of video memory per 512 map with mipmaps, against about 0.17 MB before; the files on disk are unchanged. The ribs are also painted from their own lines (`vault.mjs`), and `bake.mjs` passes the low mesh's point to `paint` as three extra arguments; the other models ignore them.
- Round 8 (597b18e7) answered the round 7 blind score: a deep plum dome, quieter than the gem, so the star is the one accent; the gem's glow down to 0.48; bolder stone courses on the drum. Round 9 (cbe944b5) adds 32 gold bolt heads on the rim and a boss at each rib's foot (baked; triangles unchanged). Round 10 (c1d2104f) gives the gold its glint: `world_model.gdshader` adds a tight sun highlight tinted by the gold itself, carried by the mask's trim channel, so only the trim shines and walls, roofs and gems stay matte (`metal_glint` 1.3, `metal_tightness` 12). It is in the shared shader, so every sculpted kind's gold trim gains it. Round 11 (the drum widening steadily instead of its late flare) was worse and is reverted: the split fell to 56, the drum swallowed the braziers' flames, and the outline barely changed at play size (`round11_rejected/notes.md`). Round 12 (a thick ring with twelve brass rivets around the door, painted as iron and then as stone) is reverted too. Its split rose to 66, but in either paint the ring bakes dark: it merges with the leaf, covers the lit drum stone around the door, and its outline is lumpy after decimation. At play size the door reads larger but not heavier (`round12_rejected/notes.md`). Round 13 (a fatter brass frame with twelve bolts, and a bolder wheel lock) is reverted as well: the wheel bakes as a black squiggle and the frame's top half takes a dark green cast (`round13_rejected/notes.md`). Each round's notes are in `round8/notes.md` to `round10/notes.md`.
- Scores (the scoring sheet's lines; the blind scorer saw pictures only, not my score):

  | Picture | Blind | Self | Target |
  |---|---|---|---|
  | vault, play camera (round 5) | 7 of 14, about 10 of 20 | | 20 of 20 (D20) |
  | vault, close zoom (round 5) | 6 of 14, about 9 of 20, line 7 at 0 | | 20 of 20 (D20) |
  | vault round 6 | not scored blind | 8 of 14, about 11.4 of 20 | |
  | vault round 7, play and close | 6 of 14 each, about 8.6 of 20; line 3 (grounding) at 0 | 9 of 14, about 12.9 of 20 | |
  | vault round 8 | not scored blind | 6 of 14, about 8.6 of 20 | |
  | vault round 9 | not scored blind | 6 of 14, about 8.6 of 20 | |
  | vault round 10 | not scored blind | 7 of 14, about 10 of 20 | |
  | heist_play (round 4) | 10 of 20, no line at 0 | | 16 of 20 (D21) |

  Neither D20's 20 of 20 nor D21's 16 of 20 is reached. D21 is a score for the whole screen: the ground, the light (LL1's tasks, not yet on main) and the crew weigh in it as much as the buildings do. It is re-scored on main after LL1-light merges.
- Still missing on the vault (the round 7 blind scorer's list, less what rounds 8 to 10 did): grounding, a contact patch and a cast shadow, which scores 0 on the branch because LL1's shadows are not on it (re-scored on main); chips and wear on the tile edges; a chunkier base and a heavy door (the gray shape still reads as a gazebo; the drum's foot already fills the plinth, which fills the tile, so the fix is in the door and the drum's detail, not a wider profile; round 12 showed that a wide surround bakes dark, so a heavier door needs a lighter, crisper frame that the bake keeps lit; round 13 showed that bigger hardware breaks in the bake at this budget, so the bake of small, deep parts needs fixing first); black slivers at the rim near the star and down the right edge; bevelled rib ends; facets from decimation at the dome's edge at the close zoom.
- Screen area at the play camera (D28, M95; reported as the card asks). Measured with each model alone, its ground piece hidden, at the heist's camera (pitch 50 degrees, orthographic, the sculpted kinds at their heist scale, side 2), counting its pixels in a 600 by 600 frame. The vault at FULL covers 23,687 pixels (MID 23,128):

  | Against | Pixels (FULL) | Vault's ratio |
  |---|---:|---:|
  | guardian post (spire) | 25,083 | 0.94 |
  | star well (spire) | 24,321 | 0.97 |
  | storehouse | 21,801 | 1.09 |
  | hearth | 18,729 | 1.26 |
  | garden | 14,074 | 1.68 |
  | beacon (kit, not sculpted) | 26,828 | 0.88 |
  | keeper's spire (kit, side 3) | 44,088 | 0.54 |

  MID gives the same order (vault 23,128; guardian post 24,741; star well 23,873; storehouse 21,178; hearth 17,926; garden 13,710). D28's 1.5 times is not met. Growing the whole vault was tried in the heist's sneak still (`tools/render/audit.py`, heist_world), and crew c0, who stands just behind the vault, loses its head (Q4, 80% seen):

  | Vault scale | Vault pixels | Ratio to guardian post / storehouse / hearth | c0's head seen |
  |---|---:|---|---:|
  | 1.00 (now) | 23,687 | 0.94 / 1.09 / 1.26 | 1.00 |
  | 1.08 | 27,629 | 1.10 / 1.27 / 1.48 | 1.00 |
  | 1.14 | 30,775 | 1.23 / 1.41 / 1.64 | 0.94 |
  | 1.20 | 34,107 | 1.36 / 1.56 / 1.82 | 0.70 |
  | 1.26 | 37,590 | 1.50 / 1.72 / 2.01 | 0.30 |

- Round 14 (WM1-R11's default, applied while the overseer has not answered; `vault/round14/notes.md`):
  - What changed: the vault's upper part grows and its foot stays the same. The drum's top flares wider and taller, the dome is wider and taller, and `VAULT_HEIGHT` is 3.45. The vault is 2.930 x 3.485 x 2.926 m.
  - Screen area at FULL: 28,151 px (MID 27,540).
    - Broad buildings: 1.50x the hearth, 2.00x the garden and 1.29x the storehouse (MID 1.54, 2.01 and 1.30).
    - Spires: 1.16x the star well and 1.12x the guardian post.
  - Why it stops below 1.5x the storehouse: the heist's world test keeps the vault under 3.0 m wide, and that test is not loosened. Height adds almost no area at the play camera's pitch.
  - Heads (Q4): c0 0.945, c2 0.974, g0 1.00, g1 0.964. c1 is 0.08 seen, as before this round (0.083), so the vault does not cause it.
  - Gray split: 60. Triangles: 1,773 FULL, 677 MID (open).
  - Height: 3.485 m is about 2.2x the old 1.6 m, against D28's "about 1.6 times". The width is about 1.6x.

  1.5 times every sculpted kind needs about 1.26, which hides c0's head (Q4 fails), puts the foot past its tile (the foot half-width test, 0.96 m) and makes the vault about twice the hero piece's size, against D28's "about 1.6 times". The figures' own shadows also fall inside the bigger ground patch (Q12: c2's shadow pixels 2,872 now, 644 at 1.14, 0 at 1.20). 1.5 times the kit's keeper's spire would need about 1.67 and is out of reach. Request WM1-R11 asked the overseer which to keep; D29 kept its default.
- Route's four conditions: (1) the gray split between the lit and shade sides is 40 or more levels for every model: hearth 48, storehouse 50, garden 50, star well 49, guardian post 45, vault 64 (rounds 9 and 10; 71 in round 8, 74 in round 7), life pylon 84, static coil 53, lantern glare 47 (43 before round 10's glint); (2) detail reads at play size first: tiles, ribs and gem on the vault, the roofs' courses on the others (see each folder's play pictures); (3) the base stands off the ground in gray: each model's plinth (see the gray pictures); (4) one neutral bake: every paint map is baked once under the same neutral light, and the hour's colour is applied at run time.
- Triangles: FULL 1,769 to 1,779 for every kind (vault 1,473 shut / 1,773 open), MID 675 to 690 (vault 575 / 675), within about 1,800 and 700. The 60,000-triangle budget of section 21.3 is shared with KT1-props (M87): whichever merges second measures it.
- Bytes on disk (paint jpg plus mask png), in MB:

  | Kind | FULL | MID | Both |
  |---|---:|---:|---:|
  | garden | .259 | .093 | .352 |
  | guardian post | .279 | .103 | .382 |
  | hearth | .241 | .078 | .319 |
  | life pylon | .290 | .115 | .405 |
  | star well | .228 | .088 | .316 |
  | storehouse | .248 | .069 | .318 |
  | vault | .317 | .113 | .430 |
  | lantern glare | .249 | .103 | .353 |
  | static coil | .286 | .115 | .401 |
  | in all | | | 3.28 |

  If "about 0.35 MB per look" means one level, every look fits (the largest is 0.317). If it means both levels together, five kinds are over by up to 0.08. Everything together is 3.28 MB against about 25 MB.
- Checks: client tests 519 ok and 25 not ok, the same 25 server-bound failures as main; export test 5 of 5. Full checks of d2fb2268, 7fdf3a69 and fe625c01 (round 10) PASS. Round 10's client tests: 519 ok, the same 25 server-bound failures as main.
- Requests: WM1-R5 to R8 granted (M82); R5 and R6 are applied, R7 is unused so far, and R8 is held for R9. WM1-R9 (LL1's test file) is granted (M91, cycle 256): it lands with R8 after main, with LL1-light in, is merged. WM1-R10 (the vault against the two spire kinds' height) was answered by D28 (M95): its default stands, measured as screen area. WM1-R11 (D28's 1.5 times against Q4 and the foot) was answered by D29 (M102, cycle 262): the default's reading, which round 14 meets (1.50 the hearth, 2.00 the garden, 1.29 the storehouse, as wide as the 3.0 m test allows).
- Before ready (D25): LL1-light (`origin/claude/3d-light`) is not on main yet (main at 42fb3636, lead cycle 256, checked at 05:31Z). Once it is: merge main, keeping LL1's and SM1's lines and both sets of world tests; apply R8 and R9 together, keeping LL1's changes; run the owners diff; render the final pictures and check the route on that main; measure the shared triangle budget if KT1-props merged first; then run the full checks on the ready sha.
- Leftover: an early run with an unset scratch path wrote a stray `/t.log` at the root of the container's filesystem, outside the repository. Its deletion was blocked; it can be removed.
- In the game: WM1-R5 (world_view.gd, heist statics) and WM1-R6 (fx_ground.gd `pieces()`: live wards and standing pylons of the sculpted kinds stand as their models; broken and dead ones stay the kit's) are on the branch, each with a test in `client/tests/world_model_tests.gd`.
- WM1-R8 (home screen) is held off the branch until main with LL1-light is merged in; WM1-R9 is granted. Its test passes, but it turns LL1's `_follow` check in `client/tests/look_light_shadows_tests.gd` red, because that file's `_footprint` measures only `StageTown.houses`. The patches do follow the model: one is laid at each building's mid, moves with it and goes with it. The two changes, to apply together after that merge:

```gdscript
# client/world/stage_town.gd, build(): after `var fine := Geo.new()`
	for c: Node in get_children():
		if c.has_meta("model"):
			c.queue_free()
	WorldModel.ask(g)
# ... and after `trim.mesh = fine.mesh()`
	for m: MeshInstance3D in WorldModel.placed(g, BuildingKit.MID):
		WorldModel.by_hour(m, view.look.hour)
		add_child(m)

# client/tests/look_light_shadows_tests.gd, _footprint(): before the return
	for c: Node in town.get_children():
		if c.has_meta("model") and not c.is_queued_for_deletion():
			box = box.merge((c as MeshInstance3D).global_transform * (c as MeshInstance3D).get_aabb())
```

  Its test, `_home_town` (a StageView and StageTown with a level 2 hearth: one model, kind hearth, at MID, at the building's mid; one after a rebuild; none after building without it), goes back into `world_model_tests.gd` with it.
- Known gap (outside the granted hooks): `WorldView.set_sky_hour` calls only `RealmKit.by_hour(statics)`, so the sculpted models keep the hour they were built at when the hour changes later.

### 3D1-WM1-hero-piece (task H)

**What is built.**

- **The vault is sculpted in code** (`tools/art/world/vault.mjs`) as
  signed distance fields, meshed and decimated to budget
  (`sdf.mjs`, `mesh.mjs`). It has three sizes of detail:
  - the large forms: dome, drum and plinth;
  - the middle: gold ribs, drum blocks, the door ring and the lanterns;
  - the small: roof scales, joints, rivets and chips.
- **It is painted** (`bake.mjs`) with its own palette per material: roof
  scales, block stone, plinth stone, the pad's flagstones, brass, gold,
  the door's dark iron, the gem, the lantern flames, and the coins of the
  hoard. The edges
  are worn, the joints darker and the gold has a highlight. The light is
  baked into the paint (form light from the game's sun, ambient
  occlusion and a cool sky lift).
- **The game adds the sun softly.** `client/world/world_model.gdshader`
  uses a wrapped light, with no outline (D16).
- **Its ground piece** (`client/world/world_model_ground.gdshader`) is one quad
  multiplied onto the ground. It carries a contact patch, a worn patch
  and a soft thrown shadow that falls away from the sun of the hour. No
  shadow map is used (D4).
- **There are two levels:** FULL for the heist and MID for home.
  `export_world.mjs` writes both into `client/art/world/` with a
  manifest.
- **The loader is `client/world/world_model.gd`** (`WorldModel.vault`,
  `by_hour`, `set_open`).

**How the game places it.** The game places the vault through
WorldView's vault piece, in the heist and in StageView's home alike, and
not through BuildingKit. So the swap is there, in `world_view.gd`'s
lines 318 to 321 (the node) and 755 to 760 (its place and the open lid):
the hunks of exception WM1-R1, granted in cycle 224. The kit's detail
level chooses FULL or MID. BuildingKit's own `vault` kind (universe
islands, the builder's town) and every other kind stay assembled. The
brief allows a better way than the kit; this is the one way that reaches
both the heist and home.

**Rounds.** There were four render-look-revise rounds, in
`docs/art/3d-quality/audit/hero/round1` to `round4`. Each holds:

- the play camera and the close zoom, panels hidden;
- both views in gray;
- the befores from main's stored day-0 shots, in the same views;
- a sheet of every audit view;
- the round's notes and score.

Round 1 holds only crops and notes. Round 4 also holds `realms.jpg`. A fifth try (a wider dome light) made no
visible change and was reverted; round 4's notes say so.

**My own score** (scoring sheet lines 1 to 7, the vault only; play
camera first, then the close zoom):

| | Before | Round 1 | Round 2 | Round 3 | Round 4 |
|---|---:|---:|---:|---:|---:|
| Total of 14 | 6 | not scored | 9 | 12 | 13 |
| Of 20 | 9 | not scored | 13 | 17 | 18.6 |

Round 1 was the first build, judged by eye in `round1/vault_crops.png`;
scoring by the sheet began in round 2.

- **Still missing:** line 2 (three tones) on the dome. The drum steps 78
  gray levels from shade to lit, but the dome's scales carry their own
  light and dark, so its shade side is only about 9 levels below its lit
  side. The fix is larger forms of light and shade on the dome than the
  scales: fewer, bigger scale rows, or a darker painted band on its
  shade side. That belongs to 3D1-WM1-buildings, if the route keeps the
  vault's dome.

**Question 1: one tinted bake or a bake per realm.** One neutral bake
with a tint mask wins.

- `round4/realms.jpg` shows, left to right:
  1. the heart's bake;
  2. the same bake tinted in the game with tidehold's colours;
  3. a bake painted for tidehold in full colour.
- 2 and 3 have the same ribs, stone and light. The tinted roof is a
  little darker and greener; the realm's roof colour in the palette can
  tune that.
- A bake per realm would cost, per building:
  - full paint: 164767 bytes;
  - mid paint: 54472 bytes;
  - together: 219239 bytes, about 0.21 MB per realm.
- The mesh and the mask would be shared. Over 7 realms that is about
  1.5 MB, about 1.3 MB more than one bake.

**Question 2: the cost.**

| Measure | Budget | Vault |
|---|---|---|
| Triangles, FULL | ≤ about 1,800 | 1478 shut, 1778 open (the lid and hoard) |
| Triangles, MID | ≤ about 700 | 575 shut, 675 open |
| Textures | one 512 paint and one mask | FULL: one 512 paint (496 × 512 atlas, JPEG) and one 512 mask (PNG); MID: one 256 of each |
| File size per look | ≤ about 0.35 MB | FULL 325367 bytes (glb 121884, paint 154162, mask 49321); MID 122632 bytes |
| Draw calls | none beyond the assembled vault's | at most 2 at either level (model and ground piece); the views' totals fall (below) |
| Hours | estimate 16 | about 5 (02:25Z to about 07:30Z, with the pre-check) |

- **Budget lines are no worse than main:**
  - heist_world: 84602 triangles and 70 draws, against 85446 and 70;
  - heist_close: 76416 and 71, against 77260 and 73;
  - realm_home: 29207 and 74, against 29790 and 76.
- **Mask figures are unchanged:** band 0.8372, panels 0.0609.
- **The visible-jump test:** the befores in each round are main's
  stored day-0 shots, beside the afters, with the same settings.

**Tests.**

- **WorldModelTests** (`client/tests/world_model_tests.gd`, in
  `run.gd`):
  - the heist and home show the vault model at FULL and MID, its foot on
    its tile, within the draw and triangle budgets;
  - the lid opens at both levels;
  - no importer LODs;
  - one bake takes every realm's colours through its mask.
- **The export is deterministic:** `node --test
  tools/art/world/test/export_world.test.mjs`, 2 of 2 pass (about
  15 s). Two exports give the same bytes, and the manifest's triangles
  are within budget.
- Request WM1-R2 (answered in cycle 228): the lead adds that line to
  `tools/check_all.sh` at the merge.
- **`run.gd` stands at gdlint's 1000-line limit** on main. So the branch
  changes one line of it, not adds one: `KitTests.new(check).run()`
  becomes `await WorldModelTests.new(self, check).run()`, and
  `WorldModelTests.run()` runs the kit's tests first (as `fix_tests.gd`
  groups several). Request WM1-R3, answered in cycle 229: the default, the swap stays.
- **`client/tests/world_tests.gd` names the world's kit of materials**,
  and its test ("every model in the world carries the toon kit's
  material") failed on the vault's own shaders (the full checks on
  1e636664). The branch adds `world_model.gdshader` and
  `world_model_ground.gdshader` to that list. Its count of at least 8
  inked figures and hero features included the assembled vault's ink
  (7 without it in the full run, on eb6256a4), so the sculpted vault's
  body counts as a hero feature only in its soft shader with no next
  pass: an inked sculpted model is a stray. The rest (a known material on
  every model, the 1.5-pixel ink, the 8, §21.2's sky) is unchanged. The file
  is outside the task's files: request WM1-R4, granted in cycle 230 as an exception.

**Asks.**

- None on `export.mjs` or `harness.js`. The world track's modules are
  new files beside them, under `tools/art/world/`.
- The merge order is the brief's: after 3D1-M1-audit-set has merged and
  day 0 is stored. Whichever of WM1 and SC1 merges second brings main in
  first.

## Tried and failed
- **The importer's own levels of detail.** At first Godot generated LODs
  from the already budgeted mesh. At home's distance the lowest of them
  dropped the MID lid, so the dome showed as a dark hollow. The vault's glbs
  are now imported with `generate_lods=false` and no shadow meshes. A test
  fails before that change and passes after it (WorldModelTests, "keeps its
  whole mesh at every distance"; abfda618).
- **A baked key light from the upper left (−x).** Rounds 1 to 3 baked the
  light from the left, while every realm's sun in the game comes from +x
  (RealmPalette LIGHTS). The two lights flattened each other, so the dome's
  shade side stayed only about 8 to 10 gray levels below its lit side
  (round 3: top 134, left 93, right 85). In round 4 the bake's key light is
  the game's sun direction, (12, 20, 8) normalised.
- **The roof tint bleeding into the gold ribs.** In the tinted tidehold
  vault the ribs turned greenish. The mask over gold is clean (G 0.002,
  B 0.767), so the green came from texture filtering at the ribs' edges
  blending in the roof's tint. The shader now weights the roof tint by
  `m.g * (1.0 - m.b)`.
