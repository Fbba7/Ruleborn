# LL1 light and look track: progress

- Status: Green. 3D1-LL1-shadows resync ready at efd9e4e4 (full checks PASS, owners diff clean).
- Progress: 0 of 3 tasks merged (3D1-LL1-shadows, then 3D1-LL1-light and 3D1-LL1-life).
- Done: the verifier's send-back (M73), all three points: home and realm pictures before and after at 12, 19 and 23; Q12's building count explained and accepted as a note; the patches follow what stands, with a test that failed first.
- Next: the verifier's second review of 3D1-LL1-shadows (it merges only after 3D1-M1-audit-set).
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-LL1-shadows: shadows and grounding (F1) | | ready (efd9e4e4, resync) | docs/art/3d-quality/audit/shadows/README.md |
| 3D1-LL1-light: three tones, key light | | not started | |
| 3D1-LL1-life: glow and life | | not started | |

## Handoff

### The resync (send-back M73), point by point
1. **Home and the realms.** Rendered before (main) and after at 12, 19 and
   23: `screen_realm.gd` (the home), `look_realms.gd` (the seven realms,
   dressed) and the heart large; pairs in `audit/shadows/home/` and
   `audit/shadows/realms/`. Two faults found and fixed on the way: the
   meadow's grass, reeds and flowers threw a speckled grit of shadow (the
   shiver, kind 8, now folds away in the shadow pass, a test in `_drift`);
   the tile patches at 3.5 cm covered the figures' 2 cm blobs in the mask's id
   pass (now 1.2 cm, `LIFT`, a test in `_patches`). One watch point: at dusk
   the well's shadow dulls the front of the house beside it (windows still
   glow); a fill on shaded fronts is 3D1-LL1-light's.
2. **Q12.** "0/1" and main's "0.971" are not the same figure: 0.971 is
   main's foot ratio, and main counts 0 of 1 shadowed too. Measured on both
   (sneak, start-12, sneak-18): the branch is darker under the house at every
   probe and counts it shadowed at noon and dusk, where main never does; at
   sneak's own hour the shadow falls right of the band the measure reads.
   Accepted as a note in the audit README, with `q12-probe.jpg`.
3. **The patches follow what stands.** `LookShadowPatches` looks over the
   statics and the view's layers four times a second (a signature of each
   piece's node, mesh, place and kind) and redraws on any change, keeping
   each piece's tiles between redraws. `_follow` places, moves and removes a
   home building and adds a piece to the statics; it failed before
   (a9c13bef). After the code review: a piece that casts no shadow (the
   home's selection ring pulses every frame while a building is chosen) is
   left out, so it no longer redraws the patches four times a second;
   `_follow` checks it and failed first.
- **The merge with main** brought `LookTests.count`, which reads
  `surface_get_array_len`; the patches' `PlaneMesh` has none, so the island
  counted 0 and the lighter level's test failed. The quad is now an
  `ArrayMesh` (160497db). The island's budget test now reads 26 draw calls,
  at its limit of 26 (the patches' one call over main's 25): any further
  island piece must fold into an existing call.
- **The home's draw calls** (a realm screen, no limit in the plan): world 76
  → 97, frame 147 → 168, shadows 3,459 → 7,310 triangles. For the phone trial
  and 3D1-LL1-light.
- **Code review** (requesting-code-review, before the hand-off): ready. Its
  Important point (the pulsing ring) is fixed at efd9e4e4. Two minor points
  left for 3D1-LL1-light: the signature does not hold the statics' own place
  (nothing moves the statics today), and the home's stand-in workers and
  plan isles, two levels under a layer, get no patch.
- **Score after the resync** (lines 2, 3, 6): the home 1, 2, 1 (about 13 of
  20, "below"); main 1, 0, 1 (about 7).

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
