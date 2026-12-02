# Round 3: the hearth, a darker shade side in the game's light

Change from round 2: `client/world/world_model.gdshader` now parts the lit
and shade sides of the sculpted buildings by itself, whichever way a
building is turned:

- the sun's wrapped-light floor is lower (0.28, was 0.42), so a face turned
  away from the sun gets less of it;
- on faces turned away from the sun, the shader takes back part of the
  realm's hand fill (`form_shade`, 0.8, times the global `look_fill` that
  `WorldLook` sets), tinted toward the toon ramp's violet. At dusk and
  night, when the sun is weak, half as much is taken back.

The paint is unchanged (the overhead key of round 2).

Gray measured on `heist_close` (mean luma of a patch, 0 to 255):

| Patch | Mean |
|---|---|
| long wall (lit) | 97.2 |
| gable (shade) | 56.1 |
| roof, front slope | 83.3 |
| roof, far slope | 87.4 |
| plinth | 57.3 |
| ground next to it | 109.7 |

Score against the route's conditions:

- Shade side at least 40 levels below the lit side: **met**, 41 levels
  (round 2: about 3 to 10). The margin is small; it is measured again on
  main once 3D1-LL1-light is there.
- Base stands off the ground in gray: **met.** The plinth reads 52 levels
  below the grass.
- Detail that reads at play size first: met (stone courses, roof tiers,
  chimney, windows).
- One neutral bake: met.

Self-score, scoring sheet lines 1 to 7 (0 to 2 each):

| Line | Score | Why |
|---|---|---|
| 1 Outline | 2 | the gable and chimney read against the grass |
| 2 Three tones | 2 | lit wall, shade gable, dark plinth |
| 3 Grounding | 1 | the thrown shadow is faint at play size |
| 4 Materials | 2 | stone, thatch, wood and iron read apart |
| 5 Three sizes of detail | 1 | the small marks are thin at play size |
| 6 Accent, stands off in gray | 2 | warm windows; base reads off the grass |
| 7 Chunky, bevelled form | 2 | soft bevels, worn lit edges |

12 of 14, about 17 of 20: **near** the bar. Still missing: a stronger
thrown shadow at play size, and broader small marks.

The vault was baked with the old sun key and still disagrees with the
turned sun; its rebake is part of its D20 rework.
