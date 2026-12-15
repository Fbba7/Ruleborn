# Phase 1: the task cards

The eleven tasks of the target slice ([`plan.md`](plan.md), section 6). The overseer wrote these cards under `CLAUDE.md` order 9.

**How these cards relate to the backlog.** The lead seeded the eleven tasks in its cycle 223, from the plan's second revision, a few minutes before these cards were on main. This page uses the lead's task names.

- **The lead's cards stand for:** the task's name, seat, model and effort, files, audit folder and deps.
- **This page stands for:** what the task must reach (its done-when), its scoring lines, and the rules below.
- **Where a seeded `done_when` differs from this page, this page wins.** The lead updates the seeded card at its next cycle. A builder that finds a difference follows this page and says so in its status file.
- The lead does not change a done-when on this page without asking the overseer in `docs/progress/requests.md`.

**What changed since the lead seeded** (the plan's third adjustment):

| Seeded card said | Now |
|---|---|
| Show toon shading beside soft shading, for the owner (hero piece, light) | Decided (D16): soft painted shading, no ink outline, on buildings, props and ground. Nothing is shown both ways |
| Show glow with and without, for the owner (light) | Decided (D12): no full-screen pass. Glow is drawn with light cards and bright paint |
| `project.godot` changes if D4 needs it (shadows) | Decided (D4): today's renderer stays. If the sun's shadow map does not show within 3 hours, the shadows are drawn |
| Buildings and props start after the owner's verdict on the hero piece | They start after the overseer's route decision (plan, section 6), written within one day of the hero piece's hand-off |
| Phone builds named for the owner (slice) | One phone build |
| The verifier rates against the bar in words | Builder and verifier score with the scoring sheet in [`reference/README.md`](reference/README.md) |

**What changed in the fourth adjustment** (1 December 2026, after the lead seeded). Request OV-R2 in `docs/progress/requests.md` asks the lead to bring its cards in line.

| Card | Change |
|---|---|
| 3D1-SC1-screen | No deps: it starts at once, on the fourth seat. It gains the markers' part of Q4 and the home framing |
| 3D1-AC1-actors | Gains the simpler far figure and the heads' part of Q4. 16 hours (was 14) |
| 3D1-M1-slice | Measures the budget and changes no figure. Checks replay and result. 4 hours (was 6) |
| 3D1-LL1-life | Gains smoke, flames and lit windows on the buildings. Holds `fx_*.gd` and `law_fx*.gd` |
| 3D1-LL1-light and 3D1-LL1-life | Their `look_*.gd` does not include `look_paint.gd` and `look_flora.gd`, which are the ground's |
| 3D1-KT1-props | Holds the `props/` folders. Asks WM1 for any change in the shared sculpting and export code |
| 3D1-WM1-buildings | The first building's pictures go to the overseer through the lead; WM1 does not wait for the answer |
| Every art task | The lead writes the verifier's result in [`audit/verdicts.md`](audit/verdicts.md), and tells the overseer of hand-offs in `requests.md` |

## Rules for every art task

These are part of each card's done-when, and the lead puts them in each art builder's launch prompt.

1. **Read first:** [`reference/README.md`](reference/README.md) (the bar and the scoring sheet), then `plan.md` sections 4, 5, 6, 7 and 8, then this card.
2. **Look and revise, at least three rounds.** Render the task's pictures, score them with the scoring sheet on the task's lines, write what is missing, revise. Keep each round's pictures in the task's audit folder, as the lead's card names it.
3. **Ship before and after.** The audit pictures the task touches, rendered from main where the task started and from the task's branch, at the same settings.
4. **Write the score** on the task's lines in the hand-off, with what is still missing.
5. **Nothing of another game is copied.**
6. **The numbers do not get worse:** the mask tool's figures and the `budget:` line.
7. `bash tools/run_checks.sh` passes.

**The verifier** (Opus 5.5 at effort high) reads `reference/README.md` and `plan.md` sections 4 and 8, runs the blind comparison, and scores the task's lines without reading the builder's score. The task merges only on a gain of "clear" or "large" on its main picture.

**The verdict is written down.** In the cycle of the review the lead adds an entry to [`audit/verdicts.md`](audit/verdicts.md): the blind comparison's gain, the verifier's score on each line, what is missing, and whether the task merged or went back.

**What the lead tells the overseer.** By an entry under "Overseer" in the "Open" part of `docs/progress/requests.md`, in the same cycle, when: the hero piece has been reviewed (passed or sent back); the first building of 3D1-WM1-buildings has its pictures in its audit folder; 3D1-M1-slice is handed off; the lead has no task it may start; a card and its seeded files do not fit and the fix would change the card's done-when. The overseer reads that section at each two-hourly check-in and answers within one day.

**A builder whose card lacks a file it needs** says so in its status file and goes on with the rest. The lead adds the file when no running task holds it.

**Decisions already made** (plan, section 12): today's renderer stays (D4); no full-screen glow, glow is drawn with light cards and bright paint (D12); the budgets of §21.3 hold (D13); buildings, props and ground are shaded softly with no ink outline (D16).

## The slice

The realm is the one `screen_heist` shows ([`baseline.md`](baseline.md)). Task 1 names it and lists the building kinds in its heist and home pictures. Those kinds are "the slice's kinds" below.

## The cards

### 3D1-M1-audit-set (task 1)

| Field | Value |
|---|---|
| Seat | M1 (measure) |
| Hours | 4 |
| Deps | none |

**Done when:** one command renders the eight audit pictures of `plan.md` section 8, each the same on two runs within the tolerances the measuring tool already uses; day 0 is rendered from main and stored in `docs/art/3d-quality/audit/day0/` with main's hash; a short page beside them names the slice's realm, hour, seed and building kinds, and says how to render one picture alone; `bash tools/run_checks.sh` passes. Not an art task: rules 2 to 4 do not apply.

### 3D1-WM1-hero-piece (task H)

| Field | Value |
|---|---|
| Seat | WM1 (world models) |
| Hours | 16 |
| Deps | none; starts at once |
| Scoring lines | 1 to 7 |

**Done when:** as [`hero-piece.md`](hero-piece.md) says. The seeded card's "toon shading and soft shading side by side" no longer applies.

### 3D1-LL1-shadows (task 2)

| Field | Value |
|---|---|
| Seat | LL1 (light and look) |
| Hours | 10 |
| Deps | none |
| Scoring lines | 3 |

**Done when:** every building, prop, tree and figure in the heist and home pictures has a soft dark patch under it and a soft thrown shadow, on today's renderer, in every realm and hour; the hand-off says why the sun's shadow map did not show; the heist stays under 150 draw calls; rules 1 to 7. **What it must beat** (`plan.md` section 12, D24): the blind comparison favours it on the slice's pictures (heist_play, heist_world, heist_close, heist_dusk, realm_home), no slice picture is worse, and the measured tolerances hold; a slight loss in another realm's dawn, dusk or night is recorded and goes to 3D1-LL1-light.

**How.** Spend at most 3 hours on the sun's shadow map. If it does not show by then, or costs more than the budget allows, draw the shadows: a soft dark flat piece under each object, shaped from its footprint and pushed along the sun's direction. The sculpted models bring their own (task H). `project.godot` stays as it is unless the shadow map shows and needs a setting.

**Files.** Drawn shadows need a new file. The lead adds `client/world/look_shadow*.gd*` to the seeded card when LL1 asks for it.

### 3D1-LL1-light (task 3)

| Field | Value |
|---|---|
| Seat | LL1 (light and look) |
| Hours | 14 |
| Deps | 3D1-LL1-shadows |
| Scoring lines | 2, 3, 6 |

**Done when:** the design's colours show as designed (the colour error fixed, with a test); buildings, props and ground are shaded softly, with a lit top, a middle side and a dark side from one key light, and no ink outline on the sculpted models (the assembled kit keeps its ink until each piece is replaced by its sculpted model, D28); figures keep their outline for now (3D1-AC1-actors decides); each of dawn, noon, dusk and night looks different on sight; at dawn, dusk and night the thrown shadows and patches of every realm take the hour's tint and soften at a low sun, never a near-black hard pool, and a self-shadow never blackens a whole side (D24: emberreach at 19 by the vault and verdant at 23 are named); no realm's picture at any hour is worse than main before the shadow pass, in a blind pick; in gray, every thrown shadow and patch stays at least 60% as bright as the lit ground beside it, and faces turned from the sun get bounced light, so no side goes black (D26, the owner's "some shadows are too dark"); grass clumps, flowers and petals cast no patch and no shadow, and bushes and hedges throw one soft shadow shaped like the bush, while the big buildings keep theirs (D26, "random shadows ... close to the bushes", "in bushes are weird"); windows and lamps are lit at dusk and night, with glow drawn by light cards and no full-screen pass; the assembled kit gets darker creases, undersides and wall feet (at most 3 hours); rules 1 to 7.

**Files.** `look_paint.gd` and `look_flora.gd` are the ground's, and this card's `look_*.gd` does not include them. If the colour fix needs one of them before 3D1-GR1-ground has started, LL1 asks the lead, who lends it for this task.

### 3D1-GR1-ground (task 4)

| Field | Value |
|---|---|
| Seat | GR1 (ground) |
| Hours | 18 |
| Deps | To start: none (D19). To merge: 3D1-LL1-shadows and 3D1-LL1-light are on main |
| Scoring lines | 3, 8 |

**Done when:** the ground is a middle tone that the buildings stand off in gray; it has broad patches of tone, a worn patch under every building and prop, paths between linked buildings and a plaza; outside the play grid there are banks, terraces and a shore; grass grows in clumps; walkable tiles stay quiet (Q5) and the play grid's heights are unchanged (a test); rules 1 to 7.

**Added by D39** (the owner on R7: "the ground looks like a green screen"; ask A12): no large area of the ground reads as one flat colour at the play camera. The ground is painted with several hues and value steps, grass strokes and tufts that read at play size, dirt and wear on paths and at every building's foot, and small scattered detail (pebbles, flowers, petals) in clumps. The verifier's verdict answers "does any large area read as a flat colour?", and the answer must be no. Opus 5.5 at effort high from its next session (order 7).

**Starting before the light (D19).** The builder works in the ground's own files and holds `look_paint.gd` and `look_flora.gd`; the light task asks it for any change there. Before the hand-off it brings main in with shadows and light merged, tunes the ground's tones under that light, and renders its before and after pictures on that main. The lead does not review it before then.

### 3D1-GR1-relief (after 3D1-GR1-ground; D40)

| Field | Value |
|---|---|
| Seat | GR1 (ground); the owner filled the seat with this task on 14 December 2026 ("Yes, put the relief task on the seat") |
| Hours | 24 |
| Deps | To start: 3D1-GR1-ground is on main (6b866116). To merge: none |
| Scoring lines | 3, 7, 8 |

**Opened by D40** (the owner, 14 December 2026: "make the inclines of the spots between rocks in the vault look actually like it in a cartoonish way, and not look like a painted screen"). The ground's relief becomes modelled geometry; paint only colours it. Opus 5.5 at effort high (order 7: it touches the ground's mesh and the play grid's height test).

**Files.** The ground's: `client/world/island_builder.gd`, `look_paint.gd`, `look_flora.gd`, and new files for the outcrops and path stones. The rocks and boulders that sit on the ground are KT1's; this card may replace how they meet the ground (their footing), not their models.

**Done when:**
- **Terraces and slopes read at the play camera:** outside the play grid the terraces rise in clear, chunky steps with rounded lips and a lit top and a shaded riser (`TERRACE` well above 0.24, sized so each step reads at the play camera), and the banks slope down to the shore with real form.
- **Rock outcrops grow out of the ground,** round the vault first: the ground rises into them with real slopes, and the spots between rocks are modelled dips and crevices that catch light on one side and fall into shade on the other, in the cartoon style (big, rounded, simple planes), not painted strokes.
- **Path stones are raised** a few centimetres with bevelled tops; the cliff edge round the island is chunky rock, not a smooth fall.
- **Tufts** that read at play size are geometry (instanced), with the painted strokes kept beneath them.
- **Darkening in crevices and at every foot** is baked into the mesh (vertex colour or a baked ambient-occlusion term), so it holds at dusk and home.
- **The play grid's rules hold:** walkable tiles keep their heights (the existing test), Q5 stays quiet, and no relief hides a unit at the play camera (the mask pass).
- **The budget holds (rule 6):** draw calls no higher than main; triangles within rule 6's phone budget.
- **The verifier** answers "is any relief only painted?" (the answer must be no) and "does any large area read as a flat colour?" (still no, D39); blind gain "clear" or "large" on every picture; none worse; rules 1 to 7.

### 3D1-GR1-grass (after 3D1-GR1-relief; D42)

| Field | Value |
|---|---|
| Seat | GR1 (ground), only when the owner fills the seat (order 10) |
| Hours | 16 |
| Deps | To start: 3D1-GR1-relief is on main (1882a3d3). To merge: none |
| Scoring lines | 3, 5, 8 |

**Opened by D42** (the owner on R8, 15 December 2026: "the grass still looks stuck to the ground with some more volume than before and also not uniform"; ask A13). Opus 5.5 at effort medium (order 7: one track's files, a judgement on looks); high if a round fails.

**Files.** The ground's: `client/world/kit_ground.gd`, `kit_ground.gdshader`, `look_flora.gd`, `look_paint.gd`, `island_builder.gd`, the relief's tuft code, and new files for the grass clumps. KT1's bushes and flowers and WM1's buildings are not this card's.

**Done when:**
- **The grass stands up at the play camera:** the meadow reads as chunky, cartoon clumps that rise off the ground, with a lit tip, a darker base and a soft contact shade where they meet the soil, so the light at each hour shows their form. Painted strokes stay only as the colour under them.
- **One even look across the field:** the clumps cover the grass areas of the play grid and the meadow round it with one consistent style and a density that changes smoothly (thinner on worn paths and at building feet, as D39 set), never patches of standing tufts beside flat paint.
- **The play grid's rules hold:** no clump hides a unit, a mark or a tile edge at the play camera (the mask pass); walkable heights unchanged.
- **The budget holds (rule 6, D41):** every triangle the grass adds counts; heist_play stays under 60,000 with at least 300 spare on the combined main, and draw calls no higher than main. If it does not fit, the cut comes from the relief outside the play grid, not from the vault.
- **The verifier** answers "does the grass look stuck to the ground?" and "is the grass uneven, flat paint beside tufts?" (both must be no) and adds a close crop of the meadow at the play camera; blind gain "clear" or "large" on heist_play and on that crop; none worse; rules 1 to 7. Heist_play's gain is judged at phone size (540 by 1170) against R9's heist_play (`audit/3D1-GR1-relief/round5/heist_play.png`), the picture the owner scored; a gain seen only in the crop does not count (D43).

### 3D1-WM1-buildings (task 5)

| Field | Value |
|---|---|
| Seat | WM1 (world models) |
| Hours | 26 |
| Deps | To start: 3D1-WM1-hero-piece and the overseer's route decision in `plan.md` section 6 (both done; D25). To merge: 3D1-LL1-shadows and 3D1-LL1-light are on main, and the pictures and the route's conditions are rendered and checked on that main |
| Scoring lines | 1 to 7 |

**Done when:** each of the slice's other building kinds loads from a sculpted model at the look the slice shows, at both detail levels, in the realm's colours; each is named from its gray shape at play size; the vault is brought to the same conditions and becomes the largest building of the realm (`plan.md` section 12, D20: about 1.6 times its height and width at the play camera, the largest building by mass and footprint, covering at the play camera at least 1.5 times the screen area of every building in the heist pictures (the hearth, the garden), and against the storehouse at home as wide as the heist test's 3.0 m allows (slim spires such as the star well and the guardian post, and the kit's kinds, stay out of the comparison and may stand taller; D28, D29), its base on its own tile, the crew's lanes open, heads and markers by it at least 80% visible), and the vault scores 20 of 20 on the scoring sheet (D20, the owner's verdict of 13:21Z: lines 1 to 7 each at 2, at the play camera and at the close zoom, scored blind by the verifier; the dome's shade side clearly darker than its lit side and its tiles reading at play size); each building's bytes are reported; the models stay inside the budgets of `plan.md` section 5; the conditions of the route decision hold (`plan.md` section 6, "The decision": the shade side of each main form at least 40 gray levels darker than its lit side; detail that reads at the play camera first; the base stands off the ground in gray; one neutral bake tinted by the game); rules 1 to 7.

**Does not start** until the overseer has written the route decision. It no longer waits for the owner's verdict.

**The first building.** WM1 puts the first building's pictures in the task's audit folder and says so in its status file. The lead tells the overseer in the same cycle. WM1 goes on with the next building; the overseer answers within one day, and its answer may change the rest.

### 3D1-KT1-props (task 6)

| Field | Value |
|---|---|
| Seat | KT1 (kit) |
| Hours | 16 |
| Deps | To start: 3D1-WM1-hero-piece and the route decision (both done; D25). To merge: 3D1-LL1-shadows and 3D1-LL1-light are on main, and the pictures and the route's conditions are rendered and checked on that main |
| Scoring lines | 8, 9; and 1 to 7 for each prop |

**Done when:** the slice's props, trees and rocks are sculpted models; props sit in groups near buildings and none is scattered evenly; the island's edge is dressed with trees, rocks and scenery, with no bare border; the lanes the crew use stay open (a test); draw calls hold; the conditions of the route decision hold (`plan.md` section 6, "The decision": the shade side of each main form at least 40 gray levels darker than its lit side; detail that reads at the play camera first; the base stands off the ground in gray; one neutral bake tinted by the game); rules 1 to 7.

**Files.** KT1 holds the `props/` folders under `tools/art/world/` and `client/art/world/`. WM1 holds the rest of those two folders: the shared sculpting and export code, and the loader. KT1 uses them as they are and asks for any change in its hand-off.

### 3D1-WM1-vault (after 3D1-WM1-buildings; D38)

**Opened by D38.** The vault's 20 of 20 (D20, the owner's verdict on R1), moved from the buildings' merge to the slice's exit. Takes WM1's seat once 3D1-WM1-buildings has merged; Opus 5.5 at effort high (a send-back route, order 7).

**Added by D40** (the owner, 14 December 2026): the vault's footing is modelled, not painted. The rock it sits on and the ground round it rise into it with real slopes and crevices, and any relief on the vault itself (joints, worn edges, plinth) is geometry that catches light and casts shadow. If the ground round the vault is 3D1-GR1-relief's, WM1 agrees the seam with that card's builder through the lead.

**Files.** As 3D1-WM1-buildings, for the vault's model, paint and loader only.

**Added by D39** (the owner on R7; asks A9 and A11): the house reaches the bar's lines 4 (three materials with worn edges and dark joints) and 5 (three sizes of detail) at the play camera, as the vault does; and the posts that carry a light (the law pylons and the ward lanterns, "the lamp posts are weird") are remade as sculpted, painted pieces with a chunky base, a clear lamp head and one accent. The card's hours rise from its share of WM1's seat; the files are WM1's.

**Done when:** the vault scores 20 of 20 on the scoring sheet at the play camera and close up, scored blind by the verifier (every line it is rated on at 2); it stays at least 1.5 times the hearth's area at play (D20, D29); the budget holds (rule 6); no picture worse than main.

### 3D1-KT1-polish (after task 6; D37)

**Opened by D37** (the owner's verdict on review R6, 8 December 2026: "Better, but not enough", the props alone 13 of 20; ask A8). Takes a seat after 3D3-SM1-polish; Opus 5.5 at effort medium (a look task in one track's files, order 7).

**Files.** As 3D1-KT1-props: the `props/` folders under `tools/art/world/` and `client/art/world/`.

**Done when:** the boulder's paint reads as stone at the play camera and close up; the blossom-tree canopies read as painted leaves, not a smear; no dark inked shard shows at the foot of any tree; the blind before-and-after on heist_close reads "clear" or "large" and heist_play is no worse (plan section 8); the budget holds (rule 6); the props' tests pass.

### 3D1-AC1-actors (task 7)

| Field | Value |
|---|---|
| Seat | AC1 (actors) |
| Hours | 16 |
| Deps | To start: 3D1-LL1-shadows (merged; D27). To merge: 3D1-LL1-light is on main, and the pictures are rendered and checked on that main |
| Scoring lines | 1, 3, 6 |

**Done when:** each figure in the heist has its own shadow; under 5% of a figure's pixels sit near the ground's gray (Q3), measured on every pixel; the outline's edge does not fade through the ground's gray but is a darker, tinted rim (D29; AC1 changes the outline's line in LL1's files by an exception the lead grants once 3D1-LL1-light is on main); crew are told from guards at a glance; the slice's cast has a sneak clip told apart from walk and run; one picture shows the figures with their thin outline and without it, on the softly shaded world, and the builder recommends one; figures that share a tile or stand together by the vault are drawn apart, so that each head is at least 80% visible (Q4), with no change to where the game's rules place them; a simpler figure is drawn at distance where the budget needs it, with nothing lost at the play camera; `art/design/` is not edited; rules 1 to 7.

### 3D1-LL1-life (task 8)

| Field | Value |
|---|---|
| Seat | LL1 (light and look) |
| Hours | 16 |
| Deps | 3D1-LL1-light |
| Scoring lines | 10 |

**Done when:** at least five kinds of ambient motion show in the slice (wind, water, smoke, flags, drifting cloud shadows); the buildings look in use, with smoke from chimneys, flames in braziers and forges, and lit windows at dusk and night; each event the player causes or suffers has an effect that reads at play size (loot taken, the vault opening, the alarm, a guard's state changing, a law firing, an order answered); effects are large, bright and short, with a hot core and a glow on the ground; short clips are shipped beside the pictures; rules 1 to 7.

**Not in this task.** The moving parts of a sculpted model (a wheel, a door, a vault's lid) come with the model, in 3D1-WM1-buildings, 3D1-KT1-props and phase 2.

**Files.** This task holds `fx_*.gd` and `law_fx*.gd`. Its `look_*.gd` does not include `look_paint.gd` and `look_flora.gd`, which are the ground's.

### 3D1-SC1-screen (task 9)

| Field | Value |
|---|---|
| Seat | SC1 (screen and markers) |
| Hours | 10 |
| Deps | none; starts at once, on the fourth seat |
| Scoring lines | 9 |

**Done when:** the clear world band on the heist is at least 55% (Q1); a threat out of view has an edge marker (Q11); one marker per actor and one per objective (Q6); every marker is at least 80% visible, by the vault too (Q4, the markers' part); at home the island is framed to fill the space between the panels; text at 200% and high contrast still pass; no frozen contract changes; rules 1 to 7.

**Files.** The home framing may need the file that holds the home camera. SC1 names it in its status file, and the lead adds it to the seeded card when no running task holds it.

### 3D1-M1-slice (task 10)

| Field | Value |
|---|---|
| Seat | M1 (measure) |
| Hours | 4 |
| Deps | every art task above |
| Scoring lines | 1 to 10 |

**Done when:** the audit set's four open notes are closed first (`tools/render/test_audit.py` runs in `tools/check_all.sh`; `--only` with an unknown name gives a clear message; `main_hash` labels a fall-back to HEAD as such; the Q3_TOL comment's wording, as `audit/verdicts.md` lists them); the heist and the home view are measured against the budgets of §21.3, and they hold; replay and result are each checked in one picture, and show the slice's layers; a board shows each audit picture on day 0 beside the slice, with the builder's score on all ten lines; the verifier, scoring blind, rates the whole heist_play picture at least 16 of 20 with no line at 0 (`plan.md` section 12, D21; under that, the lead names the lines that fall short and sends their layers back to their tasks); one phone build is named for the owner's trial under "Owner steps" in `docs/progress/requests.md`, with the steps to put it on the phone; `bash tools/run_checks.sh` passes.

**If a budget does not hold.** This task changes no figure, model or effect. It says which layer runs over and by how much, and the lead sends that layer back to its own track.

## Order

- **At once (running since cycle 223):** 3D1-M1-audit-set, 3D1-WM1-hero-piece, 3D1-LL1-shadows.
- **At once, on the fourth seat:** 3D1-SC1-screen. It shares one file with the hero piece: `client/world/world_view.gd`, where WM1 changes only the lines that build the vault's node. SC1 leaves those lines alone, and whichever of the two merges second brings main in first.
- **Then:** 3D1-LL1-light. It lifts every later picture.
- **Shadows and light come first in every cycle.** Five tasks wait on them. When several tasks are ready in the same cycle, the lead reviews and merges these two first. A ready task never waits for one that is not ready: while shadows or light is with its builder, the lead reviews and merges whatever else is ready (D19).
- **On any free seat, from 1 December 10:00Z (D19):** 3D1-GR1-ground. It starts before shadows and light have merged, in its own files, and merges only after both.
- **Then, up to four builders at once:** 3D1-AC1-actors, 3D1-LL1-life; 3D1-WM1-buildings and 3D1-KT1-props after the route decision.
- **Last:** 3D1-M1-slice.
- **Phase 3** opens once 3D1-SC1-screen has merged and its cards are on main. Its tasks take a seat only when no task above is waiting for one.
