# LL1 light and look track: progress

- Status: Green. 3D1-LL1-shadows is being made ready (r6, after the blind review).
- Progress: 0 of 3 tasks merged (3D1-LL1-shadows, then 3D1-LL1-light and 3D1-LL1-life).
- Done: the heist's sun shadows show at the play camera in every realm and hour; a soft dark patch lies under every standing tile; figures cast; stray shadows of smoke, sparks and drops removed; seven shadow tests in `client/tests/look_light_shadows_tests.gd`.
- Next: the verifier's review of 3D1-LL1-shadows (it merges only after 3D1-M1-audit-set).
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-LL1-shadows: shadows and grounding (F1) | | ready (see status file) | docs/art/3d-quality/audit/shadows/README.md |
| 3D1-LL1-light: three tones, key light | | not started | |
| 3D1-LL1-life: glow and life | | not started | |

## Handoff

### Why the sun's shadow map did not show (the card's question)
1. **The shadow reach fell short of the camera (the main cause).** The sun's
   `directional_shadow_max_distance` was 48 m, measured from the camera; the
   perspective heist camera stands about 74 m from the ground it looks at, so
   every shadow lay past the reach and was never drawn. Now four splits, a
   reach of 120 m and `fade_start` 0.93 (a test computes the farthest ground
   the camera shows at every heist zoom and checks the reach covers it).
2. **The sun stood near the camera's back**, so each shadow hid behind its own
   caster. It now stands at least 60 degrees round from the camera's back in
   every realm at every hour (tested over 7 realms × 24 hours). The moon is
   forced to the sun's side too.
3. **The sun is a small share of the light beside the sky's fill**, so taking
   the sun away darkened a face by about a tenth and read as nothing. The toon
   light now also takes back part of the fill in a cast shadow, toward violet
   (`shadow_depth` in `toon_light.gdshaderinc`), eased at a low sun and a dim
   light so dusk and night stay readable.
4. **Figures cast nothing:** `creature_model.gd` turned the figure mesh's
   shadow off (one line changed, grant LL1-R2).

### Rounds (all in docs/art/3d-quality/audit/shadows/, same settings each round)
- r0: main at 3e2efd70 (before). r1: reach, splits, sun's side, figures cast:
  faint. r2: `shadow_depth` 1.4: clear, too dark at dusk. r3: eased at a low
  sun. r4: the ground patches (one MultiMesh), stronger easing: dusk lost.
  r5: easing set back. r6 (after the blind review): smoke, sparks and drops
  cast no shadow (`kit_anim.gdshaderinc`, in the shadow pass), `shadow_depth`
  1.0, cooler tint, shadow blur 2.4: lighter, softer, violet.

### Budget (default play zoom; limits 150 draw calls, 60,000 mesh triangles)
- Heist draw calls 70 → 91; frame 120 → 141 (140 at vault); triangles in the
  shadow passes 0 → 65,256; mesh triangles 56,480 → 56,532 (sneak), 56,952
  at most (start). The mask figures get no worse (README, "Mask figures").

### Score (sheet lines 2, 3 and 6, scaled to 20)
- My score of r6: three tones 1, grounding 1, accent 1 = 3 of 6 → **10 of 20,
  "below"** (main: about 7, "far below").
- The blind verifier on r5 (subagent, at the same settings, pairs shuffled):
  picked the after picture in 5 of 5 pairs, a large gain in four and clear at
  night; scored after 1/1/1 (10 of 20). Its two worst flaws (shadows too dark,
  warm and crisp; a loose blob under the chimney smoke) are fixed in r6.
- **What is missing for a 2:** soft violet shadows with a contact patch on
  every side of each object (the patches sit under the tile, not hugging
  each piece); lamp and window glow that lifts the shadow round it (3D1-LL1-life);
  three clear tones on trees, bushes, rocks and figures (3D1-LL1-light); an
  accent and value step between the objects and the ground (with the ground
  task).

### Notes for the review
- `client/tests/shots/` was used for every picture (3D1-M1-audit-set had not
  merged; `screen_heist.gd` through `tools/render/shoot.sh`).
- `run.gd`: one line added (grant LL1-R1), and one blank line removed to stay
  at gdlint's 1000-line limit.
- `shadow_depth` reaches every view that uses the toon light: the stage's
  figure now throws a shadow on its plinth; the universe views do not change.
- Glass and water darken in a cast shadow like any lit face.
- A guard's sash and lantern (`creature_gear.gd`, not owned) still cast no
  shadow; the figure's body does. The shadow test leaves the hung gear out
  (the lantern's glow quad must never cast). Making the sash and lantern
  cast is a one-line follow-up for that file's owner.
- The checks at 9a49a086 failed one line (the figure check read the
  stand-ins only, while the full run draws character models); the check now
  walks each figure under `Rig/Figure`, models and stand-ins alike.
- `_depth` and `_drift` read shader text (headless renders draw no shadow
  map); the other checks read the scene.
- The broken roof chimney and flagpole pieces seen in some frames come from
  `building_kit.gd`, which LL1 does not own.
- With the camera turned (`world_view` turns=3) the sun can stand behind the
  camera again: request LL1-R4, default handled in 3D1-LL1-light.
- Requests LL1-R3 and LL1-R4 were answered by the lead in cycle 226 with
  their defaults (patches stay in world_look.gd; the sun's side follows the
  camera's turn in 3D1-LL1-light).

## Tried and failed
- `blend_mul` for the ground patches: under the Compatibility renderer it drew
  nothing; the patches use `blend_mix` with a dark colour.
- Grass tufts round each patch's rim: noisy at play size, dropped.
- Easing the cast term strongly at a low or dim light (r4): dusk's shadows all
  but vanished.
- A low `fade_start`: the far ground's shadows faded before the frame's edge.
- `shadow_depth` 1.4 with a warm tint: too dark, warm and crisp (the verifier).
