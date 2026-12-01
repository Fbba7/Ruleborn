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

**Done when:** every building, prop, tree and figure in the heist and home pictures has a soft dark patch under it and a soft thrown shadow, on today's renderer, in every realm and hour; the hand-off says why the sun's shadow map did not show; the heist stays under 150 draw calls; rules 1 to 7.

**How.** Spend at most 3 hours on the sun's shadow map. If it does not show by then, or costs more than the budget allows, draw the shadows: a soft dark flat piece under each object, shaped from its footprint and pushed along the sun's direction. The sculpted models bring their own (task H). `project.godot` stays as it is unless the shadow map shows and needs a setting.

**Files.** Drawn shadows need a new file. The lead adds `client/world/look_shadow*.gd*` to the seeded card when LL1 asks for it.

### 3D1-LL1-light (task 3)

| Field | Value |
|---|---|
| Seat | LL1 (light and look) |
| Hours | 14 |
| Deps | 3D1-LL1-shadows |
| Scoring lines | 2, 3, 6 |

**Done when:** the design's colours show as designed (the colour error fixed, with a test); buildings, props and ground are shaded softly, with a lit top, a middle side and a dark side from one key light, and no ink outline; figures keep their outline for now (3D1-AC1-actors decides); each of dawn, noon, dusk and night looks different on sight; windows and lamps are lit at dusk and night, with glow drawn by light cards and no full-screen pass; the assembled kit gets darker creases, undersides and wall feet (at most 3 hours); rules 1 to 7.

### 3D1-GR1-ground (task 4)

| Field | Value |
|---|---|
| Seat | GR1 (ground) |
| Hours | 18 |
| Deps | 3D1-LL1-shadows, 3D1-LL1-light |
| Scoring lines | 3, 8 |

**Done when:** the ground is a middle tone that the buildings stand off in gray; it has broad patches of tone, a worn patch under every building and prop, paths between linked buildings and a plaza; outside the play grid there are banks, terraces and a shore; grass grows in clumps; walkable tiles stay quiet (Q5) and the play grid's heights are unchanged (a test); rules 1 to 7.

### 3D1-WM1-buildings (task 5)

| Field | Value |
|---|---|
| Seat | WM1 (world models) |
| Hours | 26 |
| Deps | 3D1-WM1-hero-piece, 3D1-LL1-shadows, 3D1-LL1-light, and the overseer's route decision in `plan.md` section 6 |
| Scoring lines | 1 to 7 |

**Done when:** each of the slice's other building kinds loads from a sculpted model at the look the slice shows, at both detail levels, in the realm's colours; each is named from its gray shape at play size; the models stay inside the budgets the overseer set after the hero piece; rules 1 to 7.

**Does not start** until the overseer has written the route decision. It no longer waits for the owner's verdict. Its first building is shown to the overseer before the others are made.

### 3D1-KT1-props (task 6)

| Field | Value |
|---|---|
| Seat | KT1 (kit) |
| Hours | 16 |
| Deps | 3D1-WM1-hero-piece, 3D1-LL1-shadows, 3D1-LL1-light, and the route decision |
| Scoring lines | 8, 9; and 1 to 7 for each prop |

**Done when:** the slice's props, trees and rocks are sculpted models; props sit in groups near buildings and none is scattered evenly; the island's edge is dressed with trees, rocks and scenery, with no bare border; the lanes the crew use stay open (a test); draw calls hold; rules 1 to 7.

### 3D1-AC1-actors (task 7)

| Field | Value |
|---|---|
| Seat | AC1 (actors) |
| Hours | 14 |
| Deps | 3D1-LL1-shadows, 3D1-LL1-light |
| Scoring lines | 1, 3, 6 |

**Done when:** each figure in the heist has its own shadow; under 5% of a figure's pixels sit near the ground's gray (Q3); crew are told from guards at a glance; the slice's cast has a sneak clip told apart from walk and run; one picture shows the figures with their thin outline and without it, on the softly shaded world, and the builder recommends one; `art/design/` is not edited; rules 1 to 7.

### 3D1-LL1-life (task 8)

| Field | Value |
|---|---|
| Seat | LL1 (light and look) |
| Hours | 16 |
| Deps | 3D1-LL1-light |
| Scoring lines | 10 |

**Done when:** at least five kinds of ambient motion show in the slice (wind, water, smoke, flags, drifting cloud shadows); each event the player causes or suffers has an effect that reads at play size (loot taken, the vault opening, the alarm, a guard's state changing, a law firing, an order answered); effects are large, bright and short, with a hot core and a glow on the ground; short clips are shipped beside the pictures; rules 1 to 7.

### 3D1-SC1-screen (task 9)

| Field | Value |
|---|---|
| Seat | SC1 (screen and markers) |
| Hours | 10 |
| Deps | 3D1-LL1-light |
| Scoring lines | 9 |

**Done when:** the clear world band on the heist is at least 55% (Q1); a threat out of view has an edge marker (Q11); one marker per actor and one per objective (Q6); text at 200% and high contrast still pass; no frozen contract changes; rules 1 to 7.

### 3D1-M1-slice (task 10)

| Field | Value |
|---|---|
| Seat | M1 (measure) |
| Hours | 6 |
| Deps | every art task above |
| Scoring lines | 1 to 10 |

**Done when:** the heist holds the budgets of §21.3; a board shows each audit picture on day 0 beside the slice, with the builder's score on all ten lines; one phone build is named for the owner's trial; `bash tools/run_checks.sh` passes.

## Order

- **At once (running since cycle 223):** 3D1-M1-audit-set, 3D1-WM1-hero-piece, 3D1-LL1-shadows.
- **Then:** 3D1-LL1-light. It lifts every later picture.
- **Then, up to four builders at once:** 3D1-GR1-ground, 3D1-AC1-actors, 3D1-LL1-life, 3D1-SC1-screen; 3D1-WM1-buildings and 3D1-KT1-props after the route decision.
- **Last:** 3D1-M1-slice.
