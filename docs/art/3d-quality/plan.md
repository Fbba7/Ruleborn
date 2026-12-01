# The 3D: far better art, clean and easy to play (the plan)

The owner asked for this plan on 25 November 2026: "plan the improvement of everything that is 3D but the improvement needs to be even more than the one we did here and things will need to look cleaner and easily playable". "Here" is the interface programme of `docs/art/ui-quality/report.md`.

On 1 December 2026 the owner looked at the style frames and raised the bar, in the chat of the overseer session:

- "Today, but we need to do way way better than this in terms of quailty for the 3D".
- "I turned on Fable 5.2 to improve the plan so we make 100% sure this is way better in terms of 3D art, world characters and everything. We cannot have this amount of hours just barely improving each thing. Maybe we should develop a document where in this chat you reports to me and I audit the quality improvements once a day. Based on my feedback the plan adjusts".

This document is the plan as revised that day by the overseer, under `CLAUDE.md` order 9. The lead follows it. The owner audits its results once a day in [`owner-audit.md`](owner-audit.md), and the plan changes with what the owner says.

Hours, targets and dates are estimates and proposals, and are marked as such. The measurements were made on this branch (`0304219a` and `7223743a` for the stills of 25 November; phase 0's baseline in [`baseline.md`](baseline.md)).

## What changed in this revision

Revision of 1 December 2026. It replaces the plan of 25 November.

- **The camera is settled, so the camera work goes.** The owner picked "Today": the heist camera stays at 15 tiles across and the crew and guards stay at their true size (D3). The closer default camera, the 11-tile framing rule and the larger drawn figures are removed. Edge markers and slimmer panels stay.
- **The plan gains a bar for finish.** The old plan had fourteen targets and every one was about reading the screen. None asked the picture to look better. This revision adds thirteen finish targets (F1 to F13, section 4) for shadow, form, light, ground, buildings, density, characters, motion, life and effects.
- **One slice is brought to the full bar first.** Phase 1 is no longer "clear the screen". It is one realm's heist and the same realm at home, brought to the full finish by ten large tasks. The work spreads to the other realms and screens only after the owner says the slice is the bar (D15).
- **A task merges only if the picture is visibly better.** Every art task ships before and after pictures from fixed cameras, and a blind comparison must rate the gain "clear" or "large" (section 8).
- **Fewer, larger tasks.** About 50 tasks of 6 to 18 hours in place of about 210 tasks of about 2 hours. Each one owns a whole visible layer.
- **The owner audits once a day** ([`owner-audit.md`](owner-audit.md)). Two verdicts of "not better" in a row change the approach, not only the task list (section 8).
- **Limits that capped the quality are now questions, tried on a picture or a phone**: shadows that do not show, the renderer, glow, the triangle budget, and whether buildings should be sculpted and baked as the characters are (D4, D12, D13, D14).
- **A correction.** The old plan said all the 3D is built in code. The 43 characters are not: they are sculpted, rigged models with painted and baked textures. They are the best-made thing in the game, and the heist shows them worst (section 3).
- **Hours.** The total stays at about 470 (section 10). What changes is where the hours go: at least 80% of every remaining phase must go to tasks that change a picture.
- **Phase 1 starts now.** Its first tasks do not need the owner's phone trial. Phase 0 stays open only for that trial.

## Plan at a glance

**The finding.** The first plan would have made the game easier to read and left it looking the same. Its targets were numbers about reading the screen, its tasks were too small to change a picture, nothing at merge time asked "is this visibly better?", and it took as fixed the limits that hold the look down. Phase 0 shows the cost: about 58 hours of estimated work, and not one pixel of the game changed (section 1).

**The bar.** Two parts, both needed:

1. **It looks far better.** Thirteen finish targets (F1 to F13). Every picture in the daily audit must beat the same picture from the day before, beat the design's still, and move toward the programme's stated bar: "better than Clash of Clans, and at least three times better than the Screens v3 design" (`docs/art/3d-program.md`). The owner is the judge, once a day.
2. **It plays easily.** The reading targets of the first plan (Q1 to Q14), with the camera ones removed or changed for D3.

**Three rules that keep the hours honest (section 8).**

| Rule | What it does |
|---|---|
| The target slice | One realm is brought to the full bar and shown to the owner before any hour is spent spreading it |
| The visible-jump test | An art task merges only when a blind before-and-after comparison rates the gain "clear" or "large" |
| The owner's daily audit | The owner sees before and after pictures every day; the plan adjusts to the verdict; two "not better" verdicts in a row change the approach |

**The phases (section 6).**

| Phase | What | Hours (estimate) | Exit |
|---|---|---|---|
| 0. Measure and choose | The measuring tools, the baseline, the data spec, the style frames | 58.5 (done but for the owner's phone trial) | The phone trial is done |
| 1. The target slice | One realm's heist and its home view at the full bar: shadows, light, ground, buildings, props, characters in the scene, life, effects, a clear screen | 110 | The owner says the slice is the bar (D15) |
| 2. The six realms | The slice's finish in every realm, each with its own palette, buildings and signature | 100 | The finish targets pass in all six realms; the owner's audit agrees |
| 3. Stealth and orders | What a guard sees, how close the crew are to being seen, what an order will do. Runs beside phases 1 and 2 | 40 | Q7 and Q8 pass; find-it at 90% |
| 4. Realm screens and universe | Every other screen that shows an island, and the universe map | 70 | F12 and Q11 pass on every screen |
| 5. Characters and motion | All 43 characters: the sneak gait, turns, the character screens' staging | 60 | F7 to F9 pass for every character |
| 6. Polish and audits | Performance on a phone, two blind audits, the owner's board | 30 | Both audits done; the owner plays on a phone |
| | **Total** | **about 470** | |

**The owner's decisions (section 12).** The table is there. The ones still open: D4 (the renderer), D12 (glow), D13 (the budgets), D14 (sculpted buildings) and D15 (the slice is the bar).

**What nobody can promise.** No plan makes a result 100% sure. What this one does is make a miss show within a day, and cap what a miss can cost: one task (at most 18 hours) before the blind comparison catches it, and one day before the owner sees it.

## 1. Why the hours bought so little

Five causes. Each one has a fix in this revision.

1. **The targets were about reading, not about looking.** Q1 to Q14 measure world share, figure height, markers and framing. All fourteen could pass on a picture that looks the same as today's. Fix: the finish targets F1 to F13.
2. **The tasks were too small to change a picture.** About 210 tasks of about 2.2 hours, spread over six realms and 22 screens. A two-hour task moves a constant or adds a marker. It cannot rebuild the ground or relight a realm. Fix: about 50 tasks of 6 to 18 hours, each owning one visible layer from end to end.
3. **Nothing at merge time asked "is it visibly better?".** A task merged when its checks passed and its numbers did not get worse. Fix: the visible-jump test.
4. **The limits that cap the look were taken as fixed.** Nothing in the world casts a shadow that shows. There is no glow, no baked shading in creases, one sun with a linear tone curve, buildings with flat colour and no texture, and flat ground. The first plan worked inside all of these. Fix: each one is either removed in phase 1 or put to the owner on a picture.
5. **The first phase changed no pixel.** Phase 0's eleven tasks were estimated at 58.5 hours (against a budget of 50): a mask tool, a baseline, a data spec, a find-it test, style frames. All of it measures. None of it shows on the screen. The tools are useful and they stay, but 12% of the plan's hours went by before the game looked different. Fix: from here on, at most 20% of any phase's hours may go to tasks that change no picture.

The spread made it worse. Work that reaches six realms at once improves each one a little. The owner then sees thirty small changes and no large one. Fix: the target slice.

## 2. What the pictures show today

The stills below are from 25 November and from phase 0's style frames. The game looks the same today: nothing merged since has changed a pixel.

### 2.1 The heist, as it is (the owner's pick of camera)

![The heist today, at twice the phone's size](style-frames/today-2x.jpg)

- **The ground is a flat green disc.** Petals and firefly dots are scattered evenly over all of it. There is one short path. Nothing gives it form: no slope, no terrace, no worn track between buildings, no shore.
- **Nothing casts a shadow.** Buildings, trees and figures sit on the grass with no contact. They look pasted on.
- **The place is sparse.** One small house, the vault's dome, two pink trees, a fence, a pond, a waterfall at the back. It reads as a few objects on a lawn, not as a village someone would rob.
- **The buildings are plain.** Flat colour, no roof tiles, no trim, no lit window, no door you could name.
- **The figures are the smallest and faintest things in the picture** (23 to 28 points for the crew, 38 for a standing guard; measured).
- **Large panels** cover the top quarter and the bottom third; the sky above and below is empty violet.

![The heist's play area, and the same in grayscale](stills/heist-play-band.jpg)

With the colour removed, the figures almost vanish into the grass. The "Intruder!" bubble, the "VAULT" label and the firefly dots are the strongest shapes. For five creatures, 20% to 33% of the figure's pixels are within 18 gray levels of the grass; for three others, 8% to 13% (the character track's measurements).

![Our heist beside the design's](stills/heist-vs-design.jpg)

The design's own heist has the same small figures (about 25 pixels tall), so matching the design was never enough.

### 2.2 The realm at home

![Our realm screen beside the design's](stills/realm-vs-design.jpg)

- **Ours:** a handful of buildings with numbered markers, patches of flagstone, two waterfalls, a low-poly underside, empty sky around the island.
- **The design:** a composed village. A central tower on a round plaza, paved paths that link every building, a river, round towers, more buildings and richer ones, windows that glow.
- **The gap is composition, density and light**, not only detail.

### 2.3 The universe, the character and the builder

![Our universe map beside the design's](stills/universe-vs-design.jpg)

The islands are small and the backdrop is busy. Away from the focused realm, buildings are plain blocks. The map uses 39,695 of its 40,000 triangles.

![Our character screen beside the design's](stills/character-vs-design.jpg)

Our model is small and its name plate hides half of it. In the design the character fills about a third of the height and stands on a plate. Colours drift dark under the stage light.

![Our builder beside the design's](stills/builder-vs-design.jpg)

Large panels, a small island, unused sky.

### 2.4 What the numbers say

| Measure | Today | Limit or rule | Source |
|---|---|---|---|
| Clear world band on the heist | 39% of the height | the design has about 58% | measured on the stills |
| Panels' share of the heist screen's pixels | 37.5% | none set | the still with and without panels |
| Crew height on the heist, at 15 tiles | 23 to 28 points | 32 points (§21.1) | eight moments, projected bounds |
| Standing guard height, at 15 tiles | 38 points | 32 points (§21.1) | eight moments |
| Nearest guard fully in view and clear of the panels | 5 of 7 moments | every moment, or an edge marker | the eight-moment matrix |
| Figure pixels near the grass's gray | 8% to 33% | none set | the character track |
| Find-it test, right answers | 7 of 50 (14%) | 90% (Q9) | [`find-it.md`](find-it.md) |
| Mesh triangles, heist | 56,480 at today's camera (`baseline.md`); 56,462 in the 11-tile trial, of which figures 27,209, which is 48% | 60,000 | the shot's `budget:` line |
| Triangles the outline passes draw again | 28,966 | not counted in the budget | the same |
| Triangles drawn into the sun's shadow map | 0 on the heist, laws, replay, result and landing shots; 3,459 to 7,306 on the realm screens | none set | `baseline.md` |
| Buildings with a shadow on the ground | 0 of 1 on the heist; 0 of 3 or 0 of 4 on the realm screens | every one (F1) | `baseline.md`, the Q12 column |
| Draw calls, heist | 119 to 120 here (about 81 for the 3D alone); 127 to 145 at other moments | 150 | the shot's `budget:` line; `docs/art/tracks/t5.md` |
| Draw calls, result | up to 148 to 149 | 150 | `docs/art/tracks/t5.md` |
| Triangles, universe map | 39,695 | 40,000 | `docs/art/tracks/universe.md` |

Two facts in this table matter for the finish work:

- **Almost half the heist's triangles are a handful of figures, each about 80 pixels tall.** A character has about 5,300 triangles and is exported with no simpler version. A simpler one at heist distance would free 10,000 or more triangles for the world, with no visible loss at that size (to be shown on a blind pair before it is used).
- **A third of what the renderer draws is ink outlines**, on everything, near and far.

The measurements of the camera trial (11 and 7 tiles across) were made before D3 was decided. They are kept as pictures for the record, and nothing in this plan depends on them:

![The heist at 15, 11 and 7 tiles across, panels hidden](stills/heist-close-no-panels.jpg)

![Today's camera and the close camera, with panels](stills/heist-zoom-today-vs-close.jpg)

![Figure height against a ruler](stills/heist-figure-size.jpg)

| 15 tiles (today, kept) | 11 tiles (dropped) |
|---|---|
| ![The start of the heist at 15 tiles](stills/m-start-15.jpg) | ![The start of the heist at 11 tiles](stills/m-start-11.jpg) |
| ![The escape at 15 tiles](stills/m-escape-15.jpg) | ![The escape at 11 tiles](stills/m-escape-11.jpg) |

| At the vault, 11 tiles | The alarm, 11 tiles |
|---|---|
| ![At the vault at 11 tiles](stills/m-vault-11.jpg) | ![The alarm at 11 tiles](stills/m-alarm-11.jpg) |

![The defences screen's rehearsal tab](stills/m-defences-rehearsal.jpg)

The defences screen's rehearsal tab: 36,011 triangles, 86 draw calls in the world view.

## 3. What the 3D is made of

Read from the code on 1 December 2026. This is what the finish work has to work with.

| Part | How it is made today | What holds it down |
|---|---|---|
| **Characters** (43 kinds) | Sculpted in the design's own modules (`art/design/creatures/`), exported by `tools/art/export.mjs` to rigged models with a painted colour texture and a baked relief texture. 3,063 to 5,887 triangles, 16 to 58 bones, up to 16 body clips plus face clips | They cast no shadow. There is **no sneak clip**. In the heist they are small, grey against the grass, and float |
| **Ground and island** | Built in code at run time (`island_builder.gd`, `kit_ground.gd`). A disc that is flat under the play grid and rises to a bank at the rim; colour from two noise fields times a painted grass texture of 256 pixels | No form inside the rim, no paths between buildings, low-resolution paint, decoration scattered evenly |
| **Buildings and props** | Built in code from boxes, cylinders, prisms and lathes (`building_kit.gd`, `kit_*.gd`, `geo.gd`). 17 building kinds with four looks each, about 39 terrain features | **No textures at all**: flat colour per vertex. No shading baked into creases. Few props |
| **Light** | One sun with shadows switched on, a sky-coloured fill, a linear tone curve, height fog (`world_look.gd`) | The sun's shadows do not show (below). No glow, no lamp or window light, no colour grade |
| **Shading** | One toon look for everything: a four-step ramp, violet shade, a soft rim, a 1.5-pixel ink outline (`toon_light.gdshaderinc`) | Colours render paler than designed: the shader reads the vertex colours as linear (`docs/art/tracks/universe.md`) |
| **Effects and life** | Shader quads and instanced quads: petals, fireflies, birds, clouds, a waterfall ribbon, water. Two particle effects in all | Little moves with the wind; few events have an effect of their own |

**The shadow puzzle.** The sun has shadows switched on and the toon shader reads them (`toon_light.gdshaderinc`, the `ATTENUATION` line). The kit's pieces are set to cast. Yet no still shows a cast shadow, and the universe track wrote that directional shadows "do not show on anything drawn with `toon_light.gdshaderinc` under the Compatibility renderer here". Nobody has found out why. Phase 0's baseline gives two leads:

- **On the heist, laws, replay, result and landing shots the shadow map draws 0 triangles.** Nothing reaches it at all, so something switches the casting off for those views.
- **On the realm screens it draws 3,459 to 7,306 triangles, and still no building has a shadow on the ground** (0 of 3 or 0 of 4 in the mask's count). The shadow is drawn and then not shown, which points at the ground's shader or at the renderer.

This is the largest single gap between our picture and a good one, and it may be two small bugs. Phase 1's second task is to find the causes and make the shadows show.

**The best asset is shown worst.** The characters are well sculpted and painted. On the heist screen each is 70 to 84 pixels tall, lit flat, with no shadow, against ground of the same gray. Making them look as good as they are is mostly a matter of light, shadow, ground and contrast, not of new models.

## 4. The bar

### 4.1 Finish: thirteen targets

Each is judged on the audit pictures (section 8), by the blind comparison at merge time and by the owner once a day. Where a number exists it is given. These targets are proposals; the owner's audit can raise or change any of them.

| # | Target | Today | The bar |
|---|---|---|---|
| F1 | **Shadow.** Things stand on the ground | Nothing casts a shadow that shows | Every building, prop, tree and figure casts a soft sun shadow on the ground and on what stands behind it, in every realm and hour |
| F2 | **Form.** Shapes have depth | Flat colour per face | Creases, undersides and the foot of every wall are darker (shading baked into the models); cliff faces are darker than tops; no object is one flat colour |
| F3 | **Light.** The picture has a mood | One sun, pale colours, no glow | A clear key light, a cool violet fill and a warm rim; colours as rich as designed; windows and lamps lit at dusk and at night; dawn, noon, dusk and night each look different on sight |
| F4 | **Ground.** The land has form | A flat disc with even scatter and one path | Paths link every building; a plaza at the centre; banks, terraces and a shore with foam outside the play grid; grass in clumps; paint at four times today's resolution; walkable tiles kept quiet (Q5) |
| F5 | **Buildings.** Each is a made thing | Plain shapes, flat colour, no texture | Rounded edges, roof tiles, trims, a door, lit windows, a painted surface; each named from its gray silhouette (Q10); each holds up at the close zoom |
| F6 | **Density and composition.** The realm is a place | A few objects on a lawn | A centre, linked quarters, props clustered round the buildings (fences, lamps, crates, carts, trees, rocks, bridges), open lanes where the crew move; at least as dense and as composed as the design's realm still, side by side |
| F7 | **Characters in the scene.** They look as good as they are | Small, grey, floating | A shadow under each; under 5% of a figure's pixels near the ground's gray (Q3); a clean outline at 24 to 28 points; crew told from guards at a glance; the person the player controls is the first thing the eye finds |
| F8 | **Character screens.** The character is the picture | Small, half hidden, dark | The character fills at least a third of the height, lit from three sides, on a plate with a backdrop, in its true colours |
| F9 | **Motion.** Movement has weight | No sneak clip; snap turns | Sneak, walk and run told apart in two seconds (Q13); turns blend; a step back before a leap; feet that do not slide |
| F10 | **Life.** The world moves | Petals, fireflies, birds | Wind in grass and trees, flowing water, smoke, flags, cloud shadows that drift over the ground; at least five kinds of ambient motion in any realm view |
| F11 | **Effects.** Events show | Few have an effect | Each thing the player causes or suffers has an effect that reads at play size: loot taken, the vault opening, the alarm, a guard's state changing, a law firing, an order answered |
| F12 | **Universe.** Islands are places | Small islands, plain blocks | Each island reads as its realm from the map; the player's own is found at once |
| F13 | **It holds on a phone.** | Not measured on a phone | The frame time the phone trial sets; the budgets of D13 |

### 4.2 Reading: the fourteen qualities, after D3

| # | Quality | Today | Target | Change in this revision |
|---|---|---|---|---|
| Q1 | World share on the heist | 39% | at least 55% | Lowered from 60%: at 15 tiles the island needs its width, and the gain comes from the panels alone |
| Q2 | Figure size | crew 23 to 28 points, guards 38 | **no size target** | The owner chose true size (D3). The figures must read through F7, not through size |
| Q3 | Figure separation in gray | 8% to 33% | at most 5% | Kept; now the main test of F7 |
| Q4 | No pile-ups | fails by the vault | every head and marker at least 80% visible | Kept |
| Q5 | Quiet ground | decoration everywhere | none on walkable tiles; a path links every building | Kept; part of F4 |
| Q6 | Marker budget | several per actor | one per actor, one per objective | Kept |
| Q7 | Stealth you can read | one cone, a state name | three zones, a suspicion meter, six states | Kept (phase 3) |
| Q8 | Orders you can read | a hint line | the path, where the crew will be seen, how loud | Kept (phase 3) |
| Q9 | Find it in five seconds | 14% | at least 90% | Kept |
| Q10 | Buildings you can name | not measured | at least 90% | Kept; part of F5 |
| Q11 | Framing | nearest guard clear in 5 of 7 moments | the crew and their target in view; a threat out of view has an edge marker | Changed: the camera does not move to chase the guard |
| Q12 | Depth | no shadows | a shadow under every figure and building | Kept; replaced in practice by F1 and F2 |
| Q13 | Motion | not measured | sneak, walk, run at 90%; an answer within 0.1 seconds | Kept; part of F9 |
| Q14 | Performance | 120 to 149 draw calls; 56,462 triangles | the rule's 150 draw calls; triangles per D13 | The tightening to 120 draw calls is dropped: shadows and props need the room |

## 5. The work, layer by layer

Nine layers. The first two lift everything on screen at once, so they come first.

**L1. Shadow and light** (`world_look.gd`, `toon_light.gdshaderinc`, the shaders, `project.godot` only if D4 says so).

- Find why the sun's shadows do not show, starting from a bare scene and adding one thing at a time, and make them show. If the renderer cannot do it, draw them another way (a shadow pass of our own), or move to the Mobile renderer if the phone trial allows it (D4). One way or another, F1 is met.
- Bake shading into every model built in code: darker creases, undersides and wall feet, stored in the colours the models already carry. The characters' pipeline already does this; the kit does not.
- Fix the colour error so the design's colours show as designed.
- A light rig per realm and hour: key, fill and rim; a tone curve with richer darks; lit windows and lamps; warm pools of light at night.
- Glow, tried and shown with and without (D12).

**L2. Ground with form** (`island_builder.gd`, `kit_ground.gd`, `look_paint.gd`, `look_flora.gd`).

- Paths worn between every pair of linked buildings, a plaza at the centre, stepping stones, a shore with foam.
- Height outside the play grid: banks, terraces, rocks breaking the rim. The play grid's own heights do not change.
- Ground paint at four times today's resolution, with broad patches of colour in place of even noise; grass in clumps; flowers in drifts at the edges.
- Walkable tiles kept quiet during a heist; a faint tile grid so distance can be judged.
- Richer cliffs and underside.

**L3. Buildings** (`building_kit.gd`, `kit_buildings2.gd`, `piece_kit.gd`, `geo.gd`, new painted textures).

- Rounded edges, roof tiles, trims, doors, shutters, chimneys, lit windows, painted gradient surfaces. The look rules allow hand-painted gradient textures (§21.2); the kit uses none today.
- A stronger silhouette for each of the 17 kinds, and a clear step between its four levels.
- **A trial that decides D14.** The vault is made twice: once richer in code, once sculpted and baked through the characters' pipeline. The owner picks from the two pictures. If the sculpted one wins clearly, the hero buildings follow that route.

**L4. Props, density and composition** (`kit_features.gd`, `kit_signature.gd`, `realm_kit.gd`).

- Many more props, placed in clusters round the buildings and never on the crew's lanes: fences, lamps, crates, barrels, carts, signposts, wells, trees in groups, rocks, bridges.
- Each realm composed as a place, toward the design's realm still: a centre, quarters, a landmark that shows from every camera.
- Instanced, so the draw calls hold.

**L5. Characters in the scene** (`creature*.gd`, `creature_look.gdshaderinc`, `actor_builder.gd`).

- A cast shadow, or a shaped contact shadow that follows the pose, under every figure.
- A rim light and a value shift that lift each figure off the ground in gray. The outline tuned for a figure 24 to 28 points tall. A team accent that tells crew from guards without colour alone.
- A simpler model at heist distance, if a blind pair shows no loss, to pay for the world.
- Visible loot, footstep dust, a clear "chosen" state.

**L6. Motion** (`creature_model.gd`, `tools/art/`, the rig's clips).

- A sneak clip for every kind. It does not exist today. It is added through the export pipeline, without editing the owner's design files in `art/design/` unless the owner allows it.
- Turns that blend, a wind-up before leaps and runs, no sliding feet, a short settle on stopping.
- The camera eases after the crew.

**L7. Life and effects** (`look_*.gd`, `fx_*.gd`, `law_fx*.gd`, the kit's idle motion).

- Wind through grass, trees and flags; water that flows and laps; chimney smoke; cloud shadows crossing the ground; villagers' lights.
- An effect for each event in F11, readable at play size, within the rule that effects are particles, vertex motion or tints.

**L8. A clear screen** (`world_view.gd`, `overlay_hud.gd`, the heist's layout in `client/ui/`). What is left of the old step 1a, plus the marker rules.

- Slimmer panels, moved so the world runs on behind them (D11). Layout only.
- An edge marker for a guard or the vault when it is out of view.
- One marker language: one marker per actor and per objective, none covering what it describes.

**L9. Stealth and orders** (`fx_ground.gd`, `world_view.gd`, `client/ext/src/lib.rs`; phase 3). Unchanged from the first plan: three sight zones, a suspicion meter, six guard states each with its own icon and shape, and an order preview that shows the path, where the crew will be seen and how far the noise carries. The data it needs is frozen in [`data-spec.md`](data-spec.md).

### What changes on each screen

| Screen | Today | What changes | Phase |
|---|---|---|---|
| Heist, replay and result (the slice's realm) | Flat, sparse, no shadows, faint figures, large panels | Every layer L1 to L8 | 1 |
| The same realm at home | A few buildings on a disc, empty sky | L1 to L4 and L7, and the island framed to fill the space | 1 |
| The other five realms: heist and home | The same faults in each palette | The slice's finish, realm by realm | 2 |
| Heist, all realms | One cone, a state name, a hint line | Stealth and orders (L9) | 3 |
| Builder, curation, defences, planner, scout, observatory, landing, laws | Large panels, a small island | The finished realms, framed to fill the space | 4 |
| Universe home and zoom | Small islands, plain blocks, a busy backdrop | Islands that read as places, a calmer backdrop (F12) | 4 |
| Character, roster, Sage hall, forms, hatch, first-run | A small, half-hidden, dark model | The character large, lit and unhidden (F8) | 5 |

## 6. The phases

A phase's building tasks start when the phase before has met its exit, with two stated exceptions: phase 1 starts now, though phase 0 waits on the owner's phone trial; and phase 3 runs beside phases 1 and 2, on its own files.

### Phase 0. Measure and choose (58.5 hours estimated; done but for one item)

Done: the mask tool ([`mask.md`](mask.md)), the baseline ([`baseline.md`](baseline.md)), the find-it test ([`find-it.md`](find-it.md)), the data spec ([`data-spec.md`](data-spec.md)), the style frames ([`style-frames.md`](style-frames.md)), and the owner's pick ("Today").

Open: **the owner's phone trial** (3D0-OW-phone-trial). It now matters more than before, because it decides how much the phone can carry (D4, D12, D13). The lead names two builds for it when phase 1's shadow task has merged: one on today's renderer and one on the Mobile renderer, both with shadows. The owner reports frame rate, heat, and which looks better.

**Exit:** the phone trial is done.

### Phase 1. The target slice (about 110 hours)

One realm, the one the heist shots use, brought to the full bar in two views: its heist at today's camera, and the same realm at home. The replay and result screens share the heist's view and follow it.

**First tasks, in order.** The lead seeds them from this table. Tasks 2 and 3 come first because they lift every later picture. From task 4 on, up to four run at once, each in its own files.

| # | Task | What the owner will see | Hours (estimate) | Tier (order 7; the lead decides) |
|---|---|---|---|---|
| 1 | **The audit set.** A script that renders the fixed audit pictures (section 8); day 0 rendered and stored before any art task merges | Day 0's pictures, to compare everything against | 4 | Sonnet 5.5 medium |
| 2 | **Shadows that show** (L1). Find the cause, fix it, or draw them another way | Every building, tree and figure casts a shadow | 10 | Opus 5.5 medium; high if it stalls |
| 3 | **Colour, form and light** (L1). The colour fix, baked shading on all code-built models, the light rig, the tone curve, lit windows; glow shown with and without | Rich colour, depth in every shape, a mood per hour | 12 | Opus 5.5 medium |
| 4 | **Ground with form** (L2) | Paths, a plaza, banks, a shore, painted ground, quiet play tiles | 14 | Opus 5.5 medium |
| 5 | **Buildings to the bar** (L3), for the buildings of the slice, with the vault made both ways (D14) | Buildings that look made; the vault trial's two pictures | 18 | Opus 5.5 medium; the sculpted vault spans `tools/` and `client/`, so high |
| 6 | **Props and composition** (L4) | A village, not a lawn | 10 | Opus 5.5 medium |
| 7 | **Characters in the scene** (L5), and the sneak clip for the slice's cast (L6) | Figures that stand out, stand on the ground and sneak | 12 | Opus 5.5 high (it spans `tools/` and `client/`) |
| 8 | **Life and effects** (L7) | Wind, water, smoke, cloud shadows; an effect for each event | 14 | Opus 5.5 medium |
| 9 | **A clear screen** (L8): slimmer panels, edge markers, the marker rules; text at 200% and high contrast re-checked | More world, less panel | 10 | Opus 5.5 medium |
| 10 | **The slice, assembled.** The budget made to hold (a simpler figure at distance, outlines only where they read), the board of before and after, the phone builds | The whole slice, before and after, on a phone | 6 | Opus 5.5 medium |
| | **Total** | | **110** | |

**Exit:** F1 to F7, F9 to F11 and F13 pass on the slice; Q1, Q3 to Q6, Q11 and Q14 pass; the owner has seen the slice in the daily audit and on a phone, and says it is the bar (D15). If the owner says it is not, the work stays in the slice and the overseer revises the plan from what the owner said.

### Phase 2. The six realms (about 100 hours)

The slice's finish in Crystalline, Emberreach, Lanternvale, Skyfield, Tidehold and Verdant. The shadow, light, shading and ground systems of phase 1 are shared, so every realm gains them on the day they merge. What phase 2 adds is each realm's own work.

| Piece | Hours (estimate) |
|---|---|
| The remaining building kinds and their four levels, to the slice's bar (by the route D14 chose) | 36 |
| The remaining terrain features and props | 18 |
| Five realms' ground, palette, light rig, signature and composition (about 8 hours each) | 40 |
| The realms' boards, budgets and re-checks | 6 |
| **Total** | **100** |

**Exit:** F1 to F7, F10 and F11 pass in all six realms, heist and home; Q5, Q10 and Q14 pass in each; the owner's audit agrees.

### Phase 3. Stealth and orders (about 40 hours, beside phases 1 and 2)

The data fields of [`data-spec.md`](data-spec.md), the three sight zones, the suspicion meter, the six guard states, the order preview. It starts once the slice's task 9 has merged, since both touch the heist's markers.

**Exit:** Q7 and Q8 pass; the find-it test reaches 90% (Q9).

### Phase 4. Realm screens and universe (about 70 hours)

The other screens that show an island, framed so the island fills the space the panels leave, and the universe map rebuilt so each island reads as a place.

**Exit:** Q11 passes on every screen; F12 passes; the owner looks through the screens on a phone.

### Phase 5. Characters and motion (about 60 hours)

The sneak clip and the motion work for all 43 kinds; every creature checked at heist size and in gray; the character, roster, Sage hall, forms, hatch and first-run screens restaged (F8).

**Exit:** F7, F8 and F9 pass for every character.

### Phase 6. Polish and audits (about 30 hours)

A performance pass on a phone. Two blind audits by sessions that have not seen the work. The owner's board of every screen, day 0 beside the last day.

**Exit:** both audits are done and their misses fixed; the owner plays a heist on a phone.

## 7. Tracks and files

At most four builders at once (order 3). Each track owns its files and stays in them.

| Track | Owns | Model and effort (order 7) |
|---|---|---|
| Measure | `tools/render/`, `client/tests/shots/`, the mask tool, the find-it test, the audit set | Sonnet 5.5 medium |
| Light and look | `world_look.gd`, `toon*.gdshader*`, `look_*.gd`, the shared shaders | Opus 5.5 medium (judgement on looks) |
| Ground | `island_builder.gd`, `kit_ground.gd`, `realm_palette.gd`, `look_paint.gd`, `look_flora.gd` | Opus 5.5 medium |
| Kit | `building_kit.gd`, `kit_*.gd`, `piece_kit.gd`, `realm_kit.gd`, `geo.gd` | Opus 5.5 medium |
| Actors | `creature*.gd`, `actor_builder.gd`, `stage_hero*.gd`, `tools/art/` | Opus 5.5 medium; high where a task spans `tools/` and `client/` |
| Screen and markers | `world_view.gd`, `overlay_*.gd`, `fx_*.gd`, `law_fx*.gd`, the heist's layout | Opus 5.5 medium |
| Universe | `universe_*.gd` | Opus 5.5 medium |
| Data | `client/ext/src/lib.rs`, and `sim/` only if the spec needs it | Opus 5.5 high |

Shared files have one holder at a time, and the lead orders the tasks so: `toon_light.gdshaderinc` (the light track holds it), `world_view.gd` (the screen track holds it), `look_paint.gd` (the ground track holds it). A task that needs a change in another track's file asks for it in its hand-off.

About 50 tasks in all (estimate): ten in the slice, and tasks of 6 to 18 hours after it.

## 8. How it is checked

### The audit set

A fixed set of pictures, rendered the same way every time: the same realm, moment, hour, camera and seed. Task 1 of the slice builds the script and renders day 0.

| Picture | What it is for |
|---|---|
| The heist at the play camera, with panels | The picture the player sees |
| The same, panels hidden | The world alone |
| The heist at the close zoom, panels hidden | Finish up close: buildings, ground, figures |
| The heist at dusk | Light, windows, lamps |
| The same realm at home | Composition and density |
| The universe map | F12 |
| A character screen | F8 |
| The builder | Framing on a realm screen |

Short clips (two to four seconds) join the set when motion work starts: a sneak, a walk, a run, the vault opening.

### The visible-jump test (at every merge of an art task)

1. **The builder looks.** An art task is done by rendering, looking at the picture beside its reference, and revising, at least three rounds. The rounds' pictures are kept in the task's folder under `docs/art/3d-quality/audit/`. A builder that changes code and never looks at the result has not done the task.
2. **Before and after.** The task ships the audit pictures its work touches, rendered before (from main where it started) and after, at the same settings.
3. **The blind comparison.** The lead's verifier (Opus 5.5 at effort high, order 7) is given each pair unlabelled and in random order. For each it says which is better, names what differs, and rates the gain: none, slight, clear or large.
4. **The rule.** The task merges only if the verifier picks the "after" in every pair the task meant to change, rates the gain "clear" or "large" on the task's main picture, and finds no picture worse. A "slight" goes back to the builder with what is missing.
5. **The numbers.** The mask tool's figures (Q1, Q3 to Q6, Q11, Q12) and the `budget:` line must not get worse.

Tasks that change no picture (tools, data, performance) skip steps 1 to 4. They may take at most 20% of a phase's hours.

The first plan said "no automated judge of looks", because the interface programme's judge missed its target on all eight qualities when asked to score a screen. This test asks an easier question: of two pictures of the same view, which is better, and by how much. It is a filter that stops small changes from merging as if they were large ones. It is not the bar. The bar is the owner's eye.

### The owner's daily audit

Set out in [`owner-audit.md`](owner-audit.md). Once a day the overseer shows the owner what the 3D gained that day, with before and after pictures from the audit set, the hours spent, and what comes next. The owner gives a verdict and says what they see. The overseer records both in the owner's words and adjusts this plan; the lead follows the adjusted plan.

- **"Better", with or without notes:** the work goes on; notes become tasks or change targets.
- **"Not better" or "barely":** the overseer says the same day what will change. The next day's work is aimed at that.
- **Two such verdicts in a row:** the approach changes, not only the tasks. The lead starts no new task of the kind judged; the overseer puts a different route to the owner with pictures (for example sculpted buildings, the other renderer, a different composition) and the owner picks.
- **No verdict that day:** the work goes on inside the current phase. It does not pass a phase's exit without the owner's words.

### The checks that stay

- `bash tools/check_all.sh` must print "All checks passed" before any merge. GDScript warnings are errors.
- The find-it test, scored against the mask, for Q9, Q10 and Q13.
- The owner plays on a phone at the end of phases 1, 4 and 6.
- Two blind audits in phase 6.

## 9. What the simulation must hand the screen

Unchanged from the first plan, and now frozen in [`data-spec.md`](data-spec.md). The simulation already computes what the player needs to see; the screen is handed less.

| The simulation has | The screen is handed today | The plan adds |
|---|---|---|
| A sight cone and three ranges: `near`, `mid`, `far` (`sim/src/lib.rs`) | `cone` and `far` | `near` and `mid` |
| A suspicion value from 0 to 1000 per guard | nothing | `suspicion` |
| Six states: Unaware, Suspicious, Investigating, Alerted, Searching, Returning (`sim/src/guard.rs`) | the state's name | nothing new; the screen starts drawing all six |
| Weak vision at the corner of the eye | nothing | the corner angle |
| Noise that carries along walkable paths (`sim/src/noise.rs`) | one value (`landing_reach()`) | as the data spec sets out |

The new fields are additions to one dictionary in `client/ext/src/lib.rs`. They do not change the stored replay: tried on 25 November, the recorded replay was byte-for-byte the same with and without them (716 bytes, the same SHA-256 at two moments), and the extension's 6 tests and the simulation's 3 golden replay tests passed.

**Outside this plan.** Abilities, Cast, the Sage's powers and terrain moves such as climb, wade and leap are rules that are not built. The plan leaves room for them on screen and builds none of them.

## 10. Hours and size

**The change of size, recorded.**

| Phase (first plan → this revision) | First plan | This revision | Why |
|---|---|---|---|
| 0. Measure and choose | 50 | 58.5 | The eleven tasks' estimates as seeded; the work is done |
| 1. The heist pilot → the target slice | 90 | 110 | The slice carries the full finish for one realm, and the systems every realm shares. The camera and framing work (6 hours) is gone |
| 2. Ground, kit and light → the six realms | 110 | 100 | The shared systems are built in phase 1 |
| 3. Stealth and orders (was inside phase 1) | (inside 90) | 40 | Split out so it cannot crowd the art work, and so it runs beside it |
| 4. Realm screens and universe | 90 | 70 | The realms arrive finished; what is left is framing and the universe map |
| 5. Characters and motion | 80 | 60 | The characters need presentation and one new clip, not new models |
| 6. Polish and audits | 50 | 30 | The daily audit does much of what the end audits did |
| **Total** | **470** | **about 470** | |

- **Spent so far:** phase 0, 58.5 hours of estimates (the backlog records estimates, not hours spent). No picture changed.
- **Left:** about 410 hours, of which at least 80% must go to tasks that pass the visible-jump test.
- **Tasks:** about 50 from here, against about 210 in the first plan.
- **If it overruns as the interface programme did** (24% to 56% per phase): about 510 to 640 hours left. The interface programme was planned at 187 hours and took about 272.
- **When the owner sees results:** the first visible jump (shadows, colour, form, light) is tasks 2 and 3 of the slice, about 22 hours of work. The whole slice is about 110 hours. With four builders these are days, not weeks, but that is an estimate from one programme and not a promise.

## 11. Rules kept, and rules put to the owner

**Kept.**

- The look rules of §21.1 to §21.3: picture-book dioramas in a violet sky, chunky toy-like shapes, silhouette first, one toon look with a four-step ramp, violet-tinted shadows, ink outlines, hand-painted gradient textures and nothing photographic.
- The heist camera at 15 tiles, and figures at their true size (D3).
- The 3D draws only what `RulebornReplay`, `RulebornIsland` and screen state give it. Heists stay deterministic.
- Each track stays in its files. Nothing merges without the full checks.
- The owner's orders in `CLAUDE.md`: the stop switch, the cap of four builders, the models and efforts of order 7, the skills of order 8.

**Put to the owner, each on a picture or a phone measurement, never changed silently.**

- "Never full-screen post-processing on the phone" (§21.2), for glow only (D12).
- The triangle budgets of §21.3 (D13).
- The Compatibility renderer (D4).
- Code-built buildings (D14).

## 12. The owner's decisions

| # | Decision | State | Default if not decided |
|---|---|---|---|
| D1 | Approve the plan and its size | Approved 25 November; revised 1 December under order 9 | The owner changes anything through the daily audit |
| D2 | The definition of done | **Changed by this revision:** it looks far better (F1 to F13) and plays easily (Q1 to Q14), judged by the owner once a day | Adopted |
| D3 | Draw crew and guards larger, or bring the camera closer | **Decided 1 Dec 2026: no.** The owner picked "Today": true-size figures, 15-tile camera (`style-frames.md`; `CLAUDE.md` order 9) | |
| D4 | The renderer: today's (Compatibility) or Mobile | Open; on the phone trial's two builds | Stay on today's. Shadows must show either way (F1) |
| D5 | Hand the screen more of what the simulation computes | Adopted; frozen in `data-spec.md` | |
| D6 | The detection spec (`docs/design/spec/detection.md`) as what the screen must show | Treated as the target | |
| D7 | The builder cap | Four (order 3) | |
| D8 | Models and efforts | Order 7; the verifier is always Opus 5.5 at effort high | |
| D9 | The parked work: the BT track, icon batches 3 and 4 | Stays parked | |
| D10 | The owner's time | A few minutes a day for the audit; the phone trial; a short play session at the end of phases 1, 4 and 6 | Without a verdict the work stays inside its phase |
| D11 | Move and slim the heist's panels | Allowed: layout only, the kit's components unchanged | |
| D12 | Glow (soft light round windows, lamps and effects) on the phone, against the rule "never full-screen post-processing on the phone" | Open; shown with and without in the slice | Off, unless the owner says yes and the phone holds the frame rate |
| D13 | The triangle and draw-call budgets | Open; the slice reports what the bar costs, the phone trial what the phone carries | Today's budgets hold; the room comes from simpler far figures and fewer outlines |
| D14 | Hero buildings sculpted and baked as the characters are, or built in code | Open; on the vault trial's two pictures | Built in code |
| D15 | The slice is the bar | Open; at the end of phase 1 | No spread to the other realms without the owner's word |

## 13. Risks

| Risk | What the plan does |
|---|---|
| The work still improves each thing only a little | The visible-jump test stops a small change from merging; the daily audit shows the owner within a day; two "not better" verdicts change the approach |
| Shadows cannot be made to show on today's renderer | A shadow pass of our own, or the Mobile renderer on the phone trial's evidence (D4). F1 is not dropped |
| Code-built buildings cannot reach the bar | The vault trial shows it in the first days, and D14 opens the sculpted route |
| A builder cannot judge its own picture | Three rounds of render-and-look against a named reference are part of the task; the blind comparison and the owner's eye sit after it |
| The pictures here come from a software renderer, and a phone may look different | Phone builds at the shadow task and at the end of the slice; the owner's trial compares them |
| Richer art breaks the budgets | Nearly half the heist's triangles are figures 80 pixels tall, and a third of the drawing is outlines: both are cut first. Then D13 on phone numbers |
| Denser ground makes the heist harder to read | Q3, Q5 and the find-it test run on every candidate; walkable tiles stay quiet |
| The hours overrun | The expected range is stated; the slice proves the bar before the larger spend |
| The owner has no time on a given day | The work stays inside its phase and does not pass an exit |
| Moving the panels breaks interface checks | Layout only; text at 200% and high contrast re-checked on every candidate |

## 14. What was not checked

- **Why the shadows do not show.** The code that should draw them was read and the baseline gives two leads (section 3); the cause was not found. It is the slice's second task.
- **The frame time on a real phone.** It needs a device and the owner's trial.
- **Whether today's renderer can draw glow on the phone at speed.** To be tried in the slice.
- **How long the sculpted route takes for a building.** The vault trial measures it.
- **Other realms.** The stills here are from one realm. Phase 0's baseline measured the rest; nobody has judged their finish.
- **The hours.** They are estimates. The backlog records no hours actually spent.
- **Nothing in this revision was rendered.** It rests on the stills of 25 November, phase 0's style frames and a reading of the code. The audit set's day 0 is the first new picture.
- **The published page of 25 November** shows the first plan and is out of date.
