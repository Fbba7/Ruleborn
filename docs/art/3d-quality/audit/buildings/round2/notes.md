# Round 2: the hearth, baked for a turned building

Change from round 1: the hearth is turned a quarter in the slice, so a bake
lit from the game's sun put its baked lit side on the wrong face. The paint
now bakes turned buildings with an overhead key (`painter(table, { turns:
true })` in `tools/art/world/paint.mjs`): tops lit, sides even, undersides
dark. The game's own shader light makes the lit and shade sides.

Gray measured on `heist_close` (mean luma of a patch, 0 to 255):

| Patch | Mean |
|---|---|
| long wall (front, lower left) | 94.1 |
| gable (lower right) | 97.6 |
| roof, front slope | 91.6 |
| roof, gable-side slope | 81.2 |
| ground next to it | 116.8 |

Score against the route's conditions:

- Shade side 40 levels below lit side: **not met.** The two faces the camera
  sees both face the sun partly; they differ by about 3 to 10 levels.
- Base stands off the ground in gray: **not met.** The walls and the dark
  violet plinth read darker than the grass.
- Detail that reads at play size first: met (stone courses, roof tiers,
  chimney, windows read at play size).
- One neutral bake: met.

For round 3: raise the walls, plinth and pad so the building stands above
the ground in gray, and widen the game's lit-to-shade split on the
sculpted buildings so the sun-facing and away faces part by 40 levels.
