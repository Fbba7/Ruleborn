# The hero piece: the brief for task H

The hero piece is the first building made by the new route: the vault, and the patch of ground round it. It shows whether models sculpted in code can reach the bar ([`reference/README.md`](reference/README.md)) before the route is spread to 68 building models.

This brief is written by the overseer under `CLAUDE.md` order 9, for task `3D1-WM1-hero-piece`. The task's builder follows it. Where the task's seeded card differs (it asked for toon shading beside soft shading), this brief wins. Where the builder finds a better way and a picture shows it, the builder takes it and says so in its hand-off.

## What to read first

1. [`reference/README.md`](reference/README.md): the bar and the scoring sheet.
2. [`plan.md`](plan.md), sections 3, 4, 5 (L3), 6, 7, 8 and 12.
3. How a creature is made: `art/design/creatures/creature-kit.js`, one creature module beside it, `tools/art/export.mjs`, `tools/art/harness.js` and `client/world/creature_model.gd`.
4. How the vault is assembled today: `client/world/building_kit.gd` (`KINDS`, `LOOKS`, `FULL`, `MID`, `build`).

## What to make

**The vault, at one look** (the look the heist shot uses), by the creatures' route:

1. **A sculpt in code.** Shaped as clay, then turned into a mesh at export. Chunky and bevelled. One large form, several medium parts, small marks. It must be the vault of Ruleborn: its own shape, not a copy of any building of another game.
2. **A painted texture.** At least three materials told at a glance (for a vault: stone, dark metal, gold, and a glowing core). Lighter worn edges, darker joints, a small highlight on gold.
3. **Light stored in the paint.** Deep shade where parts meet and under overhangs, soft light from the sky, a warm tint near the ground. The sun's own light and the realm's hour are added in the game, softly, with no steps and no ink outline (decision D16).
4. **A ground piece.** A soft dark patch where the vault meets the ground, a worn patch round it, and a soft thrown shadow. These are drawn as a flat piece under the model, so they need no shadow map (decision D4).
5. **Two detail levels**, as the kit has: `FULL` for the heist and `MID` for the home camera.
6. **A loader in the game.** The game loads the finished model in place of the assembled vault. Every other kind stays assembled.

## Where the files go

| What | Where |
|---|---|
| The sculpt module and the shared sculpting code for buildings | `tools/art/world/` (new) |
| The export for buildings | `tools/art/world/` (new), beside the creatures' export, not inside it |
| The finished model and its textures | `client/art/world/` (new) |
| The loader and its shader | `client/world/world_model.gd` and a shader beside it (new) |
| The one call that places the model | `client/world/building_kit.gd`: the smallest change that swaps the vault |
| The tests | `client/tests/world_model*_tests.gd` |

- `art/design/` holds the owner's design files. Read it and import from it. Do not edit it.
- `tools/art/export.mjs` and `tools/art/harness.js` belong to the actors track. Add files beside them. Ask for any change in the hand-off.
- The export must be deterministic, as the creatures' export is: the same input gives the same bytes.

## Two questions the hero piece must answer

**1. Realm colours on a baked model.** Today a building takes its wall, roof, stone and trim colours from the realm, and its trims from the school. A painted model fixes its colours at export.

- **Try first:** one bake in neutral tones, plus a mask texture with one channel each for wall, roof, trim and glow. The game tints each channel with the realm's colours.
- **Show:** the vault in two realms' colours from one bake, beside the vault baked in full colour for one realm.
- **Decide by the pictures.** If the tinted vault scores as well as the full-colour bake, tinting is the route. If not, each realm gets its own bake, and the hand-off says what that costs in megabytes.

**2. The cost.** The hand-off reports, measured:

| Measure | Starting budget (the overseer adjusts it from these numbers) |
|---|---|
| Triangles, `FULL` | at most about 1,800 |
| Triangles, `MID` | at most about 700 |
| Textures | one 512 × 512 paint and one mask; a relief texture only if the close zoom needs it |
| File size | at most about 0.35 MB for one look |
| Draw calls added to the heist | none beyond the assembled vault's |
| Hours spent | the task's estimate is 16 |

The budgets of §21.3 hold (decision D13). Detail comes from the paint, not from triangles.

## The pictures

At each round, and in the hand-off:

1. The vault at the close zoom, panels hidden.
2. The vault at the play camera, in the heist, panels hidden.
3. The same two in gray.
4. The assembled vault of today in the same two views, for the before and after.
5. The two realm-colour pictures of question 1.

Pictures go in `docs/art/3d-quality/audit/hero/`, one folder per round.

## How the work is done

- **Look and revise, at least three rounds.** Render, score the picture with the scoring sheet (lines 1 to 7), write what is missing, revise. A round that changes code without a new picture does not count.
- **Stop sculpting detail the play camera cannot show.** Judge at the play camera first, then at the close zoom.
- **The Superpowers skills of order 8 apply** to the code: a failing test first for the export and the loader.

## Done when

- The vault loads from the finished model in the heist and at home, at both detail levels, and every other kind still shows.
- The builder's own score on lines 1 to 7 is given, with what is still missing.
- The pictures above are in the audit folder.
- The hand-off answers the two questions with numbers and pictures.
- The export is deterministic and has a test. `bash tools/run_checks.sh` passes.

The verifier then runs the blind comparison and scores lines 1 to 7. The lead writes the result in [`audit/verdicts.md`](audit/verdicts.md) and tells the overseer in the same cycle, by an entry under "Overseer" in `docs/progress/requests.md`, whether the piece passed or went back. **The overseer judges the result and decides the route** (plan, section 6, "The hero piece decides the route"), and shows the pictures to the owner the same day.
