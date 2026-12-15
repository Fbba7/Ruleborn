# The 3D: far better art, clean and easy to play (the plan)

The owner asked for this plan on 25 November 2026: "plan the improvement of everything that is 3D but the improvement needs to be even more than the one we did here and things will need to look cleaner and easily playable". "Here" is the interface programme of `docs/art/ui-quality/report.md`.

On 1 December 2026 the owner looked at the style frames and raised the bar, in the chat of the overseer session:

- "Today, but we need to do way way better than this in terms of quailty for the 3D".
- "I turned on Fable 5.2 to improve the plan so we make 100% sure this is way better in terms of 3D art, world characters and everything. We cannot have this amount of hours just barely improving each thing. Maybe we should develop a document where in this chat you reports to me and I audit the quality improvements once a day. Based on my feedback the plan adjusts".

- "The plan is not about matching the design quality is about doing way better. Closer to clash of clans level in the 3D part" (on reading the first revision).

This document is the plan as revised that day by the overseer, four times, under `CLAUDE.md` order 9. The lead follows it. The owner audits its results once a day in [`owner-audit.md`](owner-audit.md), and the plan changes with what the owner says.

Hours, targets and dates are estimates and proposals, and are marked as such. The measurements were made on this branch (`0304219a` and `7223743a` for the stills of 25 November; phase 0's baseline in [`baseline.md`](baseline.md)).

## What changed in this revision

### Fifth adjustment, 7 December 2026: the video audit

On 3 December 2026 the owner asked for a played video of every screen. The overseer recorded one: 7 min 13 s, 1080 × 2340 at 60 fps, real taps against a local server. The owner had it scored against Clash of Clans videos (100 = that game's level on the same screen) and shared the report on 7 December 2026: "This is an analysis on the video, it might help on the 3D world efforts plan. We need to return to it". The report is [`audit/video-audit-2026-12-03.md`](audit/video-audit-2026-12-03.md), unchanged. Overall **71.3 of 100**. Its own summary: the problems are structural. Text and touch targets match or beat the bar; the heist does not explain itself, there is no onboarding, the hub does not lead, and unfinished content shows.

**Corrections first: what came from the recording, not the game.**

| Finding | What really happened |
|---|---|
| D5-S06-08, the "Test realm loaded" toast | The tour's own caption. A new account's home is empty (no island, "–" counters; that part is real), so the tour loaded a level 3 test realm and said so. Not in the game |
| D6-S06-01, the "debug" Every screen grid | The game's own menu, opened from the Keeper badge (`client/world/universe_menu.gd`). The finding's point stands: seven screens are reachable only through it |
| D7-S04-05, a 250 ms delay after every tap | The tour drew its finger ring 250 ms before it pressed. Not the game's latency. Rejected |
| The clock fast-forward 8× pill | The tour's own caption. What it covers is real: the heist runs to its clock after the whole crew is out or caught |
| The jump at 5:05 | Two takes are joined there. The heist and result come from a second take on a fresh account. A change of Keeper name across the join (D5-S04-06's "Keeper 95OB") may come from the test realm, not the naming flow; check before fixing |
| D5-S31-04, the first heist ends "Partial" | Real result of the tour's scripted orders, not of a tuned first heist. The finding's point stands: the first heist should be scripted to end well |
| Taps on the open island before 5:05 | Movie mode renders slowly and the world times a hold by the wall clock, so those taps may have read as holds |
| Sound and haptics | The video is silent. Not judged |

**What the 3D plan takes from it.** The overseer decides (order 9) where each world finding goes. The UI, onboarding and shop findings are not 3D; the owner chose to return to the 3D plan, so they are recorded here and not opened (the list below the table).

| Finding | Score now | Where it goes |
|---|---|---|
| L-D4-S31-05: the alarm climbs 1/6 to 5/6 with no guard, ward or source visible | heist HUD 73.4; D4 59 | Phase 3, **3D3-SM1-finish**: each alarm step plays a world ping at its source (the guard who saw, the ward that rang), readable at today's camera, and the alarm panel pulses with it |
| D7-S31-08: a caught member vanishes, the camera jumps, only the portrait greys | D7 61.4 | Phase 3, **3D3-SM1-finish**: a world callout at the capture spot with a short burst, the member seen being caught, no camera jump |
| D4-S23-02: world markers draw over the HUD panels (heist and replay) | replay 80.4 | Phase 3, **3D3-SM1-finish**: every world mark is clipped to the playfield the panels leave |
| D7 feedback and juice, 61.4 (7.2 to 7.5 between 50 and 59) | D7 61.4 | Phase 1 task 8 (life) and phase 6: the effects pass is scored again on the same scale |
| D8-S01-13: creature renders soft, photo-like fur, ragged cut-out edges | title 97.4 | Phase 5: the finish pass on every creature includes clean alpha edges and painted, not photographic, fur at every size the screens show |
| S29 target wait 57.7, S30 landing picker 66.1: an empty box while the server answers; the island is hard to read | 57.7, 66.1 | Phase 4: the wait shows the island's silhouette, and the landing picker frames the island as the realm screens do |
| S06 home 72.9, S20 universe 73.5, S21 terrain editor 69.9 | as listed | Phase 4: these scores are the before line; its exit adds that each is scored again on the same scale and rises |
| The whole report | 71.3 | Phase 6: one of its two blind audits is this video audit run again (the same tour, the same scale), beside the 3 December scores |

**Not opened (not 3D):** the heist HUD's ability pips and alarm emphasis (D4-S31-01, -02, -03), the result's crew row and "why" (D4-S32-01), onboarding and the 73 untaught terms (D5-S06-01, -02, -03), locked systems in the hub (D5-S06-03), the empty Shop and premium lane (D9, a blocker at 39), one Back component (D8-S07-01), back popping one level (D6-S17-04), the age and naming screens (D5-S02-05, D5-S04-07). They wait for the owner's word on the UI.

Decision D32 (section 12) records this, and answers the lead's LEAD-OV13. Where the fifth adjustment adds to phases 1, 4, 5 and 6 below, it wins; their cards, when the overseer writes them (section 7), carry these items.

### Fourth adjustment, 1 December 2026: the gaps closed, and how the plan reaches the agents

The owner asked, in the chat of the overseer session: "Are there any gaps in the plan, if there are fix them and then make sure the plan reaches the agents when needed". The overseer read the plan against its task cards and against the cards the lead seeded, and found eleven gaps. Each is fixed in the text below and in [`phase1-tasks.md`](phase1-tasks.md).

| # | The gap | The fix |
|---|---|---|
| 1 | The plan named one check command and the cards another | One command: `bash tools/run_checks.sh`, which runs every check on a clean copy of the commit (section 8) |
| 2 | Phase 1's exit asked for work that no phase 1 task does: a building's four levels, blended turns, pile-ups | The exit is scoped to what the slice shows. Pile-ups (Q4) get owners: tasks 7 and 9 (section 6) |
| 3 | Framing the island at home, and the replay and result screens, had no task | Home framing joins task 9. Replay and result show the heist's own world; task 10 checks each in a picture (section 5) |
| 4 | Task 10 had to simplify the far figures, in files it does not hold | That work moves to task 7, with 2 of task 10's hours: 16 and 4. Phase 1 stays at 150 |
| 5 | "Buildings that work" was in the plan and not in the life card | Task 8 adds smoke, flames and lit windows. Moving parts come with the sculpted models |
| 6 | Every task waited on one seat (light and look), and a fourth seat stood empty | Task 9 starts at once. The lead reviews and merges tasks 2 and 3 before anything else (section 6) |
| 7 | Three pairs of tracks listed the same files | One holder for each file (section 7) |
| 8 | The phone trial: how many builds, and who names them | One trial, two runs: main once task 2 has merged, and the slice. Each is named under "Owner steps" in `docs/progress/requests.md` (phase 0) |
| 9 | The verifier's result had no place, and nothing told the overseer of a hand-off | [`audit/verdicts.md`](audit/verdicts.md), and an entry under "Overseer" in `docs/progress/requests.md` (sections 7 and 8) |
| 10 | Later phases had no task cards and no date for them | Each phase's cards have a trigger. The lead opens no later-phase task without its card (section 7) |
| 11 | The lead and the running builders had not been told | Request OV-R2 in `docs/progress/requests.md`, and `CLAUDE.md` order 9 |

Where the fourth adjustment differs from the text below it, the fourth adjustment wins.

### Third adjustment, 1 December 2026: the overseer decides, and the owner's pictures

The owner read the second revision's open decisions and answered, in the chat of the overseer session: "Then you need to be the one deciding." The owner then sent five pictures of Clash of Clans, with the words "Here are the images to help".

So the overseer decided every open decision that needs no phone and no money. Each is written in section 12. The owner's verdict in the daily audit overrules any of them.

| Decision | What the overseer decided |
|---|---|
| D4, the renderer | Today's renderer stays. Task 2 spends at most 3 hours on the sun's shadow map; if it does not show, the shadows are drawn as soft dark flat pieces. Sculpted models carry their own |
| D12, glow | No full-screen pass on the phone. Glow is drawn with light cards and bright paint |
| D13, the budgets | The budgets of §21.3 hold. Each model gets a starting budget (section 5, L3), adjusted from the hero piece's numbers |
| D15, the slice is the bar | The overseer scores the slice with the scoring sheet and decides. The owner sees it the same day, and the owner's word overrules |
| D16, shading | Buildings, props and ground are shaded softly, with no ink outline. The owner's pictures show exactly that. Whether figures keep their thin outline is decided in task 7, on one picture |
| D17, the owner's pictures | Received. [`reference/README.md`](reference/README.md) says what they show and gives the scoring sheet |
| D18, another route | The overseer decides after the hero piece. A free route is tried first |

**What stays the owner's alone:** the phone trial (it needs a phone), any spending of money, lowering the bar, and the daily verdict.

**The owner's pictures are not in this repository.** The repository is public and the pictures show another company's game. The written reference stands in for them. The overseer adds them only if the owner says so.

**Three new documents carry the plan to the agents:**

- [`reference/README.md`](reference/README.md): the bar in words, and a scoring sheet of ten lines that every art builder, the verifier and the overseer use. Day 0 scores 3 of 20.
- [`hero-piece.md`](hero-piece.md): the brief for task H.
- [`phase1-tasks.md`](phase1-tasks.md): the slice's eleven task cards, under the task names the lead seeded in its cycle 223. They give each task's done-when after the third adjustment.

**A phase's exit no longer waits for the owner's words.** The overseer decides it with the scoring sheet, records it in [`owner-audit.md`](owner-audit.md) and shows the owner. The owner's "not better" still stops the work and changes it (section 8).

Where the third adjustment differs from the text below, the third adjustment wins.

### Second revision, 1 December 2026: the bar is Clash of Clans level

The owner read the first revision and corrected its bar: "The plan is not about matching the design quality is about doing way better. Closer to clash of clans level in the 3D part". The first revision still measured several targets against the design's stills. This one does not.

- **The bar is the finish of Clash of Clans, in Ruleborn's own world.** Section 4 says what that finish is made of, part by part. The design's stills stay in section 2 as a record of where the game stands. No target is measured against them any more.
- **Buildings and props are sculpted and baked, not assembled from plain shapes.** Boxes and cylinders in one flat colour cannot reach this bar. The route the characters already use (a detailed sculpt, a painted texture, shade worked out in advance) becomes the route for everything in the world (D14).
- **The route is tested first, on one hero piece.** In the first days one building and the ground round it are taken as far as the route can go, and shown to the owner against the bar. If it falls short, the owner is offered other routes before more hours are spent (D18).
- **The toon shading is put to the owner.** Clash of Clans is softly shaded and painted. Our world uses a four-step ramp and ink outlines. The slice shows both on one picture and the owner picks (D16).
- **Every art task is rated against the bar**, not only against the day before (section 8).
- **The hours rise.** About 680 in place of about 470, about 620 of them still to do (section 10). Most of the rise is the buildings: 17 kinds with four levels each, each now a sculpted model. The figure is an estimate; the hero piece measures the real rate.

### First revision, 1 December 2026

It replaced the plan of 25 November. Where the second revision differs (the bar, the hours, D14), the second revision wins.

- **The camera is settled, so the camera work goes.** The owner picked "Today": the heist camera stays at 15 tiles across and the crew and guards stay at their true size (D3). The closer default camera, the 11-tile framing rule and the larger drawn figures are removed. Edge markers and slimmer panels stay.
- **The plan gains a bar for finish.** The old plan had fourteen targets and every one was about reading the screen. None asked the picture to look better. This revision adds thirteen finish targets (F1 to F13, section 4) for shadow, form, light, ground, buildings, density, characters, motion, life and effects.
- **One slice is brought to the full bar first.** Phase 1 is no longer "clear the screen". It is one realm's heist and the same realm at home, brought to the full finish by ten large tasks (eleven since the second revision: the hero piece). The work spreads to the other realms and screens only after the owner says the slice is the bar (D15).
- **A task merges only if the picture is visibly better.** Every art task ships before and after pictures from fixed cameras, and a blind comparison must rate the gain "clear" or "large" (section 8).
- **Fewer, larger tasks.** About 50 tasks of 6 to 18 hours (6 to 26 since the second revision) in place of about 210 tasks of about 2 hours. Each one owns a whole visible layer.
- **The owner audits once a day** ([`owner-audit.md`](owner-audit.md)). Two verdicts of "not better" in a row change the approach, not only the task list (section 8).
- **Limits that capped the quality are now questions, tried on a picture or a phone**: shadows that do not show, the renderer, glow, the triangle budget, and whether buildings should be sculpted and baked as the characters are (D4, D12, D13, D14).
- **A correction.** The old plan said all the 3D is built in code. The 43 characters are not: they are sculpted, rigged models with painted and baked textures. They are the best-made thing in the game, and the heist shows them worst (section 3).
- **Hours.** The total stayed at about 470 in this revision; the second revision raises it to about 680 (section 10). What changed here is where the hours go: at least 80% of every remaining phase must go to tasks that change a picture.
- **Phase 1 starts now.** Its first tasks do not need the owner's phone trial. Phase 0 stays open only for that trial.

## Plan at a glance

**The finding.** The first plan would have made the game easier to read and left it looking the same. Its targets were numbers about reading the screen, its tasks were too small to change a picture, nothing at merge time asked "is this visibly better?", and it took as fixed the limits that hold the look down. Phase 0 shows the cost: about 58 hours of estimated work, and not one pixel of the game changed (section 1).

**The bar.** Two parts, both needed:

1. **It looks far better: Clash of Clans level.** The finish of that game, part by part (section 4), in Ruleborn's own world and shapes. Thirteen finish targets (F1 to F13) carry it. Every picture in the daily audit must beat the same picture from the day before, and each layer is rated on how far it stands from the bar. The design's stills are not the bar. The owner is the judge, once a day.
2. **It plays easily.** The reading targets of the first plan (Q1 to Q14), with the camera ones removed or changed for D3.

**Four rules that keep the hours honest (sections 6 and 8).**

| Rule | What it does |
|---|---|
| The hero piece | One building and the ground round it are taken to the bar in the first days, to show whether the route can reach Clash of Clans level at all |
| The target slice | One realm is brought to the full bar and shown to the owner before any hour is spent spreading it |
| The visible-jump test | An art task merges only when a blind before-and-after comparison rates the gain "clear" or "large" |
| The owner's daily audit | The owner sees before and after pictures every day; the plan adjusts to the verdict; two "not better" verdicts in a row change the approach. The overseer decides the open decisions; the owner's verdict overrules |

**The phases (section 6).**

| Phase | What | Hours (estimate) | Exit |
|---|---|---|---|
| 0. Measure and choose | The measuring tools, the baseline, the data spec, the style frames | 58.5 (done but for the owner's phone trial) | The phone trial is done |
| 1. The target slice | One realm's heist and its home view at the full bar: the hero piece, shadows, light, ground, sculpted buildings and props, characters in the scene, life, effects, a clear screen | 150 | Every layer rated "near" or "at" the bar; the overseer decides that the slice is the bar, and the owner has not said otherwise (D15) |
| 2. The six realms | The slice's finish in every realm: every building kind and level sculpted, each realm with its own palette and signature | 250 | The finish targets pass in all six realms; the owner's audit agrees |
| 3. Stealth and orders | What a guard sees, how close the crew are to being seen, what an order will do. Runs beside phases 1 and 2 | 40 | Q7 and Q8 pass; find-it at 90% |
| 4. Realm screens and universe | Every other screen that shows an island, and the universe map | 70 | F12 and Q11 pass on every screen |
| 5. Characters and motion | All 43 characters: the sneak gait, turns, a finish pass where the close zoom shows one below the bar, the character screens' staging | 80 | F7 to F9 pass for every character |
| 6. Polish and audits | Performance on a phone, two blind audits, the owner's board | 30 | Both audits done; the owner plays on a phone |
| | **Total** | **about 680** | |

**The decisions (section 12).** The table is there. On 1 December the owner told the overseer to decide ("Then you need to be the one deciding"). The overseer decided D4, D12, D13, D15, D16 and D18, and D17 is answered by the owner's five pictures. Four things stay the owner's alone: the phone trial, any spending of money, lowering the bar, and the daily verdict, which overrules any decision of the overseer.

**What nobody can promise.** No plan makes a result 100% sure. Nobody yet knows whether models sculpted in code by agents can reach the finish of a game made by a studio of artists. The hero piece answers that in the first days, for about 16 hours of work. After it, a miss shows within a day and its cost is capped: one task (at most 26 hours) before the blind comparison catches it, and one day before the owner sees it.

## 1. Why the hours bought so little

Six causes. Each one has a fix in this revision.

1. **The targets were about reading, not about looking.** Q1 to Q14 measure world share, figure height, markers and framing. All fourteen could pass on a picture that looks the same as today's. Fix: the finish targets F1 to F13.
2. **The tasks were too small to change a picture.** About 210 tasks of about 2.2 hours, spread over six realms and 22 screens. A two-hour task moves a constant or adds a marker. It cannot rebuild the ground or relight a realm. Fix: about 50 tasks of 6 to 26 hours, each owning one visible layer from end to end.
3. **Nothing at merge time asked "is it visibly better?".** A task merged when its checks passed and its numbers did not get worse. Fix: the visible-jump test.
4. **The limits that cap the look were taken as fixed.** Nothing in the world casts a shadow that shows. There is no glow, no baked shading in creases, one sun with a linear tone curve, buildings with flat colour and no texture, and flat ground. The first plan worked inside all of these. Fix: each one is either removed in phase 1 or put to the owner on a picture.
5. **The first phase changed no pixel.** Phase 0's eleven tasks were estimated at 58.5 hours (against a budget of 50): a mask tool, a baseline, a data spec, a find-it test, style frames. All of it measures. None of it shows on the screen. The tools are useful and they stay, but 12% of the plan's hours went by before the game looked different. Fix: from here on, at most 20% of any phase's hours may go to tasks that change no picture.
6. **The reference was the design's stills.** The first plan, and the first revision after it, asked a realm to be "at least as dense and as composed as the design's still". The owner's bar is far higher: the finish of Clash of Clans. And the way the world is built (plain shapes in one flat colour) cannot reach that bar however long it is tuned. Fix: the reference of section 4, sculpted buildings and props, and the hero piece.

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
- **The design's still is not the bar.** It is shown to place where the game stands. The bar is section 4's reference, which is well above both pictures.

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

This is the largest single gap between our picture and a good one, and it may be two small bugs. Phase 1's task 2 is to find the causes and make the shadows show.

**The best asset is shown worst.** The characters are well sculpted and painted. On the heist screen each is 70 to 84 pixels tall, lit flat, with no shadow, against ground of the same gray. Making them look as good as they are is mostly a matter of light, shadow, ground and contrast, not of new models.

**Two ways of making things, and only one can reach the bar.**

- **The characters are sculpted.** Each is shaped as soft clay in code (`art/design/creatures/creature-kit.js`), turned into a surface, painted, and given shade worked out in advance in its creases. `tools/art/export.mjs` writes the finished model with its textures. This is why they look made.
- **The world is assembled.** Each building, prop and rock is put together at run time from boxes, cylinders and prisms in one flat colour. However long this is tuned, a box stays a box.

The second revision moves the world to the first way (L3, D14). Everything is still made in code, as the look rules ask; no file is drawn by hand.

## 4. The bar

### The reference: Clash of Clans level

The owner's bar, in their words: "Closer to clash of clans level in the 3D part". The programme's first line says the same (`docs/art/3d-program.md`): "better than Clash of Clans, and at least three times better than the Screens v3 design".

**What is taken from it is the level of finish, not the look.** Ruleborn keeps its own world: floating islands in a violet sky, its own creatures, buildings and palettes. Nothing of Clash of Clans is copied: no model, shape, character, texture or layout.

**What that finish is made of.** This table was written from knowledge of the game. On 1 December the owner sent five pictures of it, and the overseer checked the table against them. [`reference/README.md`](reference/README.md) says what the pictures show, in more detail, and gives the scoring sheet. Where the two differ, the reference wins.

| Part | Clash of Clans level | Ours today |
|---|---|---|
| Models | Every building and prop is a sculpted object: thick rounded edges, uneven planks and stones, chips and dents, parts that overlap and lean. Nothing is a plain box or cylinder | Boxes, cylinders and prisms |
| Materials | Each material is told at a glance: stone, timber, metal, cloth, thatch, gold. Each is painted, with lighter worn edges and darker joints | One flat colour per part, no texture |
| Light | Soft light worked out in advance and stored in the art: a warm sun, cool soft shadows, light bounced between surfaces, deep shade where things meet. As far as is publicly known, that game's buildings are 3D models rendered ahead of time with full lighting | One flat sun, no shadow |
| Ground | Painted, varied ground. Every object sits in its own soft shadow and worn patch. The edges of the village are dressed with trees, rocks and scenery | A flat disc with even scatter |
| Density | The screen is full of made things, and the play area still reads clearly | A few objects on a lawn |
| Levels | A building's level shows at once: new materials, more parts, more gold | Four looks per kind, with small steps between them |
| Characters | Strong, simple shapes and colours that read at thumb size and stand out from the ground | Well sculpted, shown small and grey |
| Motion | Snappy, with wind-up and follow-through. Everything idles. Buildings work: smoke, wheels, flames | No sneak clip, snap turns, little idle life |
| Effects | Chunky, bright and short. Every tap and event answers | Few effects |
| Polish | No flat patch, no hard seam, no object without a detail that rewards a close look | Not there |

**How the reference is used.**

- Every finish target below is written to this level.
- Every art task's main picture is rated against it (section 8): far below, below, near, or at the bar.
- The slice closes only when every layer is rated "near" or "at" on the scoring sheet. The overseer decides it and shows the owner; the owner's word overrules.
- The owner sent five pictures of the bar on 1 December (D17). They are not in this repository, which is public. [`reference/README.md`](reference/README.md) stands in for them.

### 4.1 Finish: thirteen targets

Each is written to the level of the reference above. Each is judged on the audit pictures (section 8), by the blind comparison at merge time and by the owner once a day. Where a number exists it is given. These targets are proposals; the owner's audit can raise or change any of them.

| # | Target | Today | The bar |
|---|---|---|---|
| F1 | **Shadow.** Things stand on the ground | Nothing casts a shadow that shows | Every building, prop, tree and figure casts a soft sun shadow on the ground and on what stands behind it, in every realm and hour |
| F2 | **Form.** Shapes have depth | Flat colour per face | Soft shade worked out in advance and stored in every model: deep where things meet and under every overhang, lighter on worn edges, warmed by light bounced from the ground; cliff faces darker than tops; no object is one flat colour and none has a plain, hard face |
| F3 | **Light.** The picture has a mood | One sun, pale colours, no glow | A clear key light, a cool violet fill and a warm rim; colours as rich as designed; windows and lamps lit at dusk and at night; dawn, noon, dusk and night each look different on sight |
| F4 | **Ground.** The land has form | A flat disc with even scatter and one path | Paths link every building; a plaza at the centre; banks, terraces and a shore with foam outside the play grid; grass in clumps; paint at four times today's resolution; walkable tiles kept quiet (Q5) |
| F5 | **Buildings.** Each is a made thing | Plain shapes, flat colour, no texture | Sculpted, not assembled: thick rounded edges, uneven planks and stones, roof tiles, trims, a door, lit windows; each material painted and told at a glance; each level a clear step up in materials and parts; each named from its gray silhouette (Q10); each rewards the close zoom |
| F6 | **Density and composition.** The realm is a place | A few objects on a lawn | A centre, linked quarters, props clustered round the buildings (fences, lamps, crates, carts, trees, rocks, bridges), open lanes where the crew move; the island's edge dressed with trees, rocks and scenery; the screen full of made things, rated "near" or "at" the reference for density |
| F7 | **Characters in the scene.** They look as good as they are | Small, grey, floating | A shadow under each; under 5% of a figure's pixels near the ground's gray (Q3); a clean outline at 24 to 28 points; crew told from guards at a glance; the person the player controls is the first thing the eye finds |
| F8 | **Character screens.** The character is the picture | Small, half hidden, dark | The character fills at least a third of the height, lit from three sides, on a plate with a backdrop, in its true colours |
| F9 | **Motion.** Movement has weight | No sneak clip; snap turns | Sneak, walk and run told apart in two seconds (Q13); turns blend; a step back before a leap; feet that do not slide |
| F10 | **Life.** The world moves | Petals, fireflies, birds | Wind in grass and trees, flowing water, smoke, flags, cloud shadows that drift over the ground; at least five kinds of ambient motion in any realm view |
| F11 | **Effects.** Events show | Few have an effect | Each thing the player causes or suffers has an effect that reads at play size: loot taken, the vault opening, the alarm, a guard's state changing, a law firing, an order answered |
| F12 | **Universe.** Islands are places | Small islands, plain blocks | Each island reads as its realm from the map; the player's own is found at once |
| F13 | **It holds on a phone.** | Not measured on a phone | The frame time the phone trial sets; the budgets of §21.3 and of L3 (D13) |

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

**L1. Shadow and light** (`world_look.gd`, `toon_light.gdshaderinc`, the shaders, a new shadow file; `project.godot` is not changed, D4).

- Shadows that show, on today's renderer (D4). Spend at most 3 hours finding why the sun's shadow map does not show, starting from a bare scene and adding one thing at a time. If it does not show by then, or costs more than the budget allows, draw the shadows: a soft dark flat piece under each object, shaped from its footprint and pushed along the sun's direction. The sculpted models bring their own dark patch and shadow piece (L3). One way or another, F1 is met.
- Shade worked out in advance in every model. The sculpted models get it from their export (L3). The kit's assembled models get a simple version (darker creases, undersides and wall feet, stored in the colours they already carry) so the five realms not yet rebuilt look better while they wait. This stop-gap is kept small: at most 3 hours.
- Fix the colour error so the design's colours show as designed.
- A light rig per realm and hour: key, fill and rim; a tone curve with richer darks; lit windows and lamps; warm pools of light at night.
- Glow drawn with light cards and bright paint: a soft bright card behind each window, lamp, fire and effect, and a warm patch on the ground under it. No full-screen pass (D12).
- Soft painted shading on buildings, props and ground: a lit top, a middle side and a dark side from one key light, with no steps and no ink outline (D16). Figures keep their thin outline until task 7 shows them with and without it.

**L2. Ground with form** (`island_builder.gd`, `kit_ground.gd`, `look_paint.gd`, `look_flora.gd`).

- Paths worn between every pair of linked buildings, a plaza at the centre, stepping stones, a shore with foam.
- Height outside the play grid: banks, terraces, rocks breaking the rim. The play grid's own heights do not change.
- Painted ground at four times today's resolution, with broad patches of colour in place of even noise; grass in clumps; flowers in drifts at the edges.
- Every building and prop sits in the ground: a worn patch and a soft dark ring where it meets the grass, so nothing looks placed on top.
- Walkable tiles kept quiet during a heist; a faint tile grid so distance can be judged.
- Richer cliffs and underside.

**L3. Buildings and props, sculpted** (new sculpt modules and their export in `tools/art/world/`; the finished models in `client/art/world/`; a loader, `client/world/world_model.gd`; `building_kit.gd` and `realm_kit.gd` to place them).

This is the largest change of the second revision (D14).

- **Each building and prop is sculpted in code**, the way the characters are: shaped as clay, with thick rounded edges, uneven planks and stones, chips and dents, and parts that overlap and lean. The sculpt is turned into a model at export time.
- **Each is painted, material by material.** Stone, timber, metal, cloth, thatch and gold each get their own painted surface, with lighter worn edges and darker joints. The look rules allow hand-painted textures and nothing photographic (§21.2). A relief texture carries the fine detail the triangles cannot.
- **Each carries its own soft light.** Deep shade where parts meet and under overhangs, and a warm tint from the ground, worked out at export and stored in the model's texture.
- **Each look is a clear step up**: new materials, more parts, more gold. A stronger silhouette for each of the 17 kinds. The kit has four looks per kind, at levels 1, 4, 7 and 10 (`LOOKS` in `building_kit.gd`), so the full set is 68 building models.
- **Two detail levels**, as the kit has: `FULL` for the heist and `MID` for the home camera.
- **Realm and school colours.** Today a building takes its wall, roof, stone and trim colours from the realm and its trims from the school. The hero piece tries one neutral bake with a mask texture that the game tints, against a full-colour bake per realm, and the overseer picks from the pictures ([`hero-piece.md`](hero-piece.md), question 1).
- **Starting budgets per model** (D13), adjusted by the overseer from the hero piece's numbers: a building at most about 1,800 triangles at `FULL` and about 700 at `MID` (the vault, the hero piece, at most 2,950 at `FULL` and 0.40 MiB: D41); a prop at most about 400; one 512 × 512 paint and one mask per look; a relief texture only on the largest pieces; about 25 MB for all building and prop models together.
- **The game loads finished models.** It no longer assembles buildings from plain shapes. Until a kind's sculpt exists, its assembled version stays in place.
- **The owner's design files are not edited.** The new sculpt modules live in a folder of their own, not in `art/design/`. They may read the characters' kit; they change nothing in it.
- **The hero piece comes first** (phase 1, task H). It tests whether this route reaches the bar before the route is spread.

**L4. Props, density and composition** (`kit_features.gd`, `kit_signature.gd`, `realm_kit.gd`).

- Many more props, each sculpted as the buildings are (L3), placed in clusters round the buildings and never on the crew's lanes: fences, lamps, crates, barrels, carts, signposts, wells, trees in groups, rocks, bridges.
- Each realm composed as a place: a centre, quarters, a landmark that shows from every camera. The island's edge is dressed with trees, rocks and scenery that frame the play area.
- The screen is full of made things, and the lanes the crew use still read clearly.
- Instanced, and with shared texture sheets, so the draw calls hold.

**L5. Characters in the scene** (`creature*.gd`, `creature_look.gdshaderinc`, `actor_builder.gd`).

- A cast shadow, or a shaped contact shadow that follows the pose, under every figure.
- A rim light and a value shift that lift each figure off the ground in gray. The outline tuned for a figure 24 to 28 points tall. A team accent that tells crew from guards without colour alone.
- A simpler model at heist distance, if a blind pair shows no loss, to pay for the world.
- Visible loot, footstep dust, a clear "chosen" state.

**L6. Motion** (`creature_model.gd`, `tools/art/`, the rig's clips).

- A sneak clip for every kind. It does not exist today. It is added through the export pipeline, without editing the owner's design files in `art/design/` unless the owner allows it.
- Turns that blend, a wind-up before leaps and runs, follow-through after them, no sliding feet, a short settle on stopping. Motion is snappy, not floaty.
- Buildings work: smoke, turning wheels, flames, a door that opens.
- The camera eases after the crew.

**L7. Life and effects** (`look_*.gd`, `fx_*.gd`, `law_fx*.gd`, the kit's idle motion).

- Wind through grass, trees and flags; water that flows and laps; chimney smoke; cloud shadows crossing the ground; villagers' lights.
- An effect for each event in F11: chunky, bright and short, readable at play size, within the rule that effects are particles, vertex motion or tints.

**L8. A clear screen** (`world_view.gd`, `overlay_hud.gd`, the heist's layout in `client/ui/`). What is left of the old step 1a, plus the marker rules.

- Slimmer panels, moved so the world runs on behind them (D11). Layout only.
- An edge marker for a guard or the vault when it is out of view.
- One marker language: one marker per actor and per objective, none covering what it describes.

**L9. Stealth and orders** (`fx_ground.gd`, `world_view.gd`, `client/ext/src/lib.rs`; phase 3). Unchanged from the first plan: three sight zones, a suspicion meter, six guard states each with its own icon and shape, and an order preview that shows the path, where the crew will be seen and how far the noise carries. The data it needs is frozen in [`data-spec.md`](data-spec.md).

### What changes on each screen

| Screen | Today | What changes | Phase |
|---|---|---|---|
| Heist, replay and result (the slice's realm) | Flat, sparse, no shadows, faint figures, large panels | Every layer L1 to L8. Replay and result show the heist's own world, so they take the layers with no task of their own; task 10 checks each in a picture | 1 |
| The same realm at home | A few buildings on a disc, empty sky | L1 to L4 and L7, and the island framed to fill the space (task 9) | 1 |
| The other five realms: heist and home | The same faults in each palette | The slice's finish, realm by realm; every building kind and level sculpted | 2 |
| Heist, all realms | One cone, a state name, a hint line | Stealth and orders (L9) | 3 |
| Builder, curation, defences, planner, scout, observatory, landing, laws | Large panels, a small island | The finished realms, framed to fill the space | 4 |
| Universe home and zoom | Small islands, plain blocks, a busy backdrop | Islands that read as places, a calmer backdrop (F12) | 4 |
| Character, roster, Sage hall, forms, hatch, first-run | A small, half-hidden, dark model | The character large, lit and unhidden (F8) | 5 |

## 6. The phases

A phase's building tasks start when the phase before has met its exit, with two stated exceptions: phase 1 starts now, though phase 0 waits on the owner's phone trial; and phase 3 runs beside phases 1 and 2, on its own files.

### Phase 0. Measure and choose (58.5 hours estimated; done but for one item)

Done: the mask tool ([`mask.md`](mask.md)), the baseline ([`baseline.md`](baseline.md)), the find-it test ([`find-it.md`](find-it.md)), the data spec ([`data-spec.md`](data-spec.md)), the style frames ([`style-frames.md`](style-frames.md)), and the owner's pick ("Today").

Open: **the owner's phone trial** (3D0-OW-phone-trial). It measures how much the phone can carry. The renderer is decided (D4: today's), so the trial has two runs. The lead names main's commit for the first run when phase 1's shadow task has merged; task 10 names the slice for the second. Each is named under "Owner steps" in `docs/progress/requests.md`, with the steps to put the build on the phone. The owner reports frame rate and heat. The first run closes phase 0; the second is F13. If the phone does not hold the frame rate, the overseer lowers the budgets of L3 from those numbers.

**Exit:** the phone trial is done.

### Phase 1. The target slice (about 150 hours)

One realm, the one the heist shots use, brought to the full bar in two views: its heist at today's camera, and the same realm at home. The replay and result screens share the heist's view and follow it.

**First tasks, in order.** The lead seeded them in its cycle 223, under its own task names. [`phase1-tasks.md`](phase1-tasks.md) writes this table out as task cards under those names, with their scoring lines and their done-when. Where a seeded card differs, the card in `phase1-tasks.md` wins. Task H starts at once and runs beside tasks 1 to 3, in its own files. Task 9 also starts at once, on the fourth seat: it shares one file with task H (`world_view.gd`, where task H changes only the lines that build the vault's node, and task 9 leaves those lines alone), and its gain (more world, less panel) does not wait for the light. Tasks 2 and 3 come before the rest because they lift every later picture. Every other task waits on them, so the lead reviews and merges them before anything else in a cycle. From task 4 on, up to four run at once, each in its own files.

| # | Task | What the owner will see | Hours (estimate) | Tier (order 7; the lead decides) |
|---|---|---|---|---|
| 1 | **The audit set.** A script that renders the fixed audit pictures (section 8); day 0 rendered and stored before any art task merges | Day 0's pictures, to compare everything against | 4 | Sonnet 5.5 medium |
| H | **The hero piece** (L3). The vault and the patch of ground round it, sculpted, painted and lit as far as the route can go, and loaded into the game. Shown at the close zoom and at the play camera, shaded softly with no ink outline (D16). The brief is [`hero-piece.md`](hero-piece.md) | One building at the bar, or the proof that this route does not reach it | 16 | Opus 5.5 high (it spans `tools/` and `client/`) |
| 2 | **Shadows that show** (L1). Find the cause, fix it, or draw them another way | Every building, tree and figure casts a shadow | 10 | Opus 5.5 medium; high if it stalls |
| 3 | **Colour, form and light** (L1). The colour fix, the light rig, the tone curve, lit windows, the stop-gap shade on the kit; glow drawn with light cards, no full-screen pass (D12); soft shading with no ink outline on buildings, props and ground (D16) | Rich colour, depth in every shape, a mood per hour | 14 | Opus 5.5 medium |
| 4 | **Ground with form** (L2) | Paths, a plaza, banks, a shore, painted ground, every object sitting in the ground, quiet play tiles | 18 | Opus 5.5 medium |
| 5 | **Buildings to the bar** (L3): the slice's other building kinds, sculpted by the route the hero piece proved | Buildings that look made, each material told at a glance | 26 | Opus 5.5 high (it spans `tools/` and `client/`) |
| 6 | **Props and composition** (L4): the slice's props, trees and rocks sculpted; the realm composed; its edge dressed | A village, not a lawn | 16 | Opus 5.5 medium |
| 7 | **Characters in the scene** (L5), and the sneak clip for the slice's cast (L6); a simpler figure at distance, so the budget holds; heads kept clear of each other (Q4) | Figures that stand out, stand on the ground and sneak | 16 | Opus 5.5 high (it spans `tools/` and `client/`) |
| 8 | **Life and effects** (L7) | Wind, water, smoke, cloud shadows; smoke, flames and lit windows on the buildings; an effect for each event | 16 | Opus 5.5 medium |
| 9 | **A clear screen** (L8): slimmer panels, edge markers, the marker rules, markers kept clear of each other (Q4); the island framed to fill the space at home; text at 200% and high contrast re-checked | More world, less panel | 10 | Opus 5.5 medium |
| 10 | **The slice, assembled.** The budget measured (a layer that runs over goes back to its own track), replay and result checked in a picture, the board of before and after with each layer's score on the scoring sheet, the phone build | The whole slice, before and after, on a phone | 4 | Opus 5.5 medium |
| | **Total** | | **150** | |

**The hero piece decides the route.** When task H is done, the overseer scores its pictures with the scoring sheet (lines 1 to 7), writes the route decision here and in section 12, and shows the pictures to the owner in the chat the same day, without waiting for the daily report. The owner's word overrules the overseer's score.

- **Near or at the bar (14 of 20 or more, no line at 0):** tasks 5 and 6 follow the same route, inside the budgets the overseer sets from the hero piece's numbers.
- **Below the bar:** tasks 5 and 6 do not start. The overseer says what is missing. If one more round on the same route can fix it, the hero piece gets that round (at most 8 hours). If not, the overseer tries the free route first: the same sculpts, lit and rendered by an offline tool (D18, route a). A route that costs money, or a lower bar, is put to the owner, who alone decides it. Tasks 2 to 4 and 7 to 9 go on meanwhile, since every route needs them.
- **Until the overseer has written the decision:** task 5 does not start. The overseer writes it within one day of the hero piece's hand-off.

**The decision, 1 December 2026, 12:20Z: the route spreads.** The hero piece merged at cec2fbe6. The overseer scored its round 4 pictures itself on lines 1 to 7: outline 2, three tones 1, grounding 2, materials 2, three sizes of detail 1, accent 2, chunky and bevelled 2. That is 12 of 14, about 17 of 20: near the bar, no line at 0. The verifier scored 13 of 14. So tasks 5 and 6 follow the same route, with four conditions taken from what the vault still lacks:

- **Light and shade are painted in large forms.** On each building's main form the shade side is at least 40 gray levels darker than the lit side, measured on the gray picture (the vault's dome has 9). The vault is brought to this in task 5.
- **Detail reads at the play camera.** At play size the vault's roof tiles blur into a fine pattern. Each building has fewer, larger medium parts, judged at the play camera first and at the close zoom second.
- **The base stands off the grass in gray.** The vault's plinth is close to the grass's value at the play camera.
- **The vault is the largest building (the owner's verdict, 1 December 2026; D20).** The owner judged the hero piece "Better, but not enough": "The objective needs to be bigger. Since the vault is the objective it seems too small". In task 5 the vault grows to about 1.6 times its height and width at the play camera, taller and wider than any other building of the realm. Its base stays on its tile; the growth is in its upper part. The owner's next verdict (13:21Z) asks it to "look better like a 20/20 in your evaluation": the vault, as the objective, must score 20 of 20 on the scoring sheet, every line it is rated on (1 to 7) at 2 at both the play camera and the close zoom, before task 5 merges.
- **One neutral bake, tinted by the game** (the hero piece's question 1): no bake per realm. The budgets of section 5 hold. Task 5 reports each building's bytes.

The gain at the play camera is "clear", not "large": one small building changed in a scene that is otherwise as before. The scene changes only when shadows, light, ground and the other buildings land.

Task H also measures how many hours one sculpted building takes. Phase 2's hours are corrected from that figure, and the correction is recorded in section 10.

**Exit:** F1 to F7 and F9 to F11 pass on the slice, as far as the slice reaches: F5 at the one look the slice shows (the step up between levels is phase 2's), and F9 as sneak, walk and run told apart for the slice's cast (blended turns, the step back before a leap and feet that do not slide are phase 5's); Q1, Q3 to Q6, Q11 and Q14 pass; every layer is rated "near" or "at" the bar on the scoring sheet (section 8); the overseer has scored the slice, decided that it is the bar (D15), recorded that in `owner-audit.md` and shown the owner. F13 passes when the owner has run the phone build; until then the spread starts on the budgets as they stand. If the owner says the slice is not the bar, the work stays in the slice and the overseer revises the plan from what the owner said.

### Phase 2. The six realms (about 250 hours)

The slice's finish in Crystalline, Emberreach, Lanternvale, Skyfield, Tidehold and Verdant. The shadow, light, shading and ground systems of phase 1 are shared, so every realm gains them on the day they merge. What phase 2 adds is each realm's own work, and every building and prop sculpted.

| Piece | Hours (estimate) |
|---|---|
| The 17 building kinds at their four looks by level (68 models), sculpted to the slice's bar (about 7 hours a kind; the slice's kinds gain their other levels here) | 120 |
| The terrain features and props, about 39, sculpted | 40 |
| Five realms' ground, palette, light rig, signature, composition and dressed edge (about 14 hours each) | 70 |
| The realms' boards, ratings against the bar, budgets and re-checks | 20 |
| **Total** | **250** |

The 120 hours for buildings is the least certain figure in the plan. Task H measures it.

**Exit:** F1 to F7, F10 and F11 pass in all six realms, heist and home; Q5, Q10 and Q14 pass in each; no building or prop in any realm is still assembled from plain shapes; the owner's audit agrees.

### Phase 3. Stealth and orders (about 42 hours, beside phases 1 and 2; D23 added 2)

The data fields of [`data-spec.md`](data-spec.md), the three sight zones, the suspicion meter, the six guard states, the order preview. It starts once the slice's task 9 has merged, since both touch the heist's markers. Its tasks take a seat only when no phase 1 art task is waiting for one. The overseer writes its cards when task 9 is handed off (handed off 1 December 09:17Z; the cards are in [`phase3-tasks.md`](phase3-tasks.md)).

**Exit:** Q7 and Q8 pass; the find-it test reaches 90% (Q9).

### Phase 4. Realm screens and universe (about 70 hours)

The other screens that show an island, framed so the island fills the space the panels leave, and the universe map rebuilt so each island reads as a place.

**Exit:** Q11 passes on every screen; F12 passes; the owner looks through the screens on a phone.

### Phase 5. Characters and motion (about 80 hours)

The sneak clip and the motion work for all 43 kinds; every creature checked at heist size, at the close zoom and in gray, with a finish pass on any that falls below the bar beside the new buildings; the character, roster, Sage hall, forms, hatch and first-run screens restaged (F8).

**Exit:** F7, F8 and F9 pass for every character.

### Phase 6. Polish and audits (about 30 hours)

A performance pass on a phone. Two blind audits by sessions that have not seen the work. The owner's board of every screen, day 0 beside the last day.

**Exit:** both audits are done and their misses fixed; the owner plays a heist on a phone.

## 7. Tracks and files

At most four builders at once (order 3). Each track owns its files and stays in them.

| Track | Owns | Model and effort (order 7) |
|---|---|---|
| Measure | `tools/render/`, `client/tests/shots/`, the mask tool, the find-it test, the audit set | Sonnet 5.5 medium |
| Light and look | `world_look.gd`, `toon*.gdshader*`, `look_*.gd` (not `look_paint.gd` and `look_flora.gd`), `fx_*.gd` and `law_fx*.gd` (life and effects), the shared shaders | Opus 5.5 medium (judgement on looks) |
| Ground | `island_builder.gd`, `kit_ground.gd`, `realm_palette.gd`, `look_paint.gd`, `look_flora.gd` | Opus 5.5 medium |
| World models | The sculpt modules for buildings, the shared sculpting and export code under `tools/art/world/`, the finished models under `client/art/world/`, the loader for them in the client | Opus 5.5 high (it spans `tools/` and `client/`) |
| Kit | `building_kit.gd`, `kit_*.gd`, `piece_kit.gd`, `realm_kit.gd`, `geo.gd`: placing the models, composition, the assembled versions while they last; the sculpt modules and models of props, in the `props/` folders under `tools/art/world/` and `client/art/world/` | Opus 5.5 medium |
| Actors | `creature*.gd`, `actor_builder.gd`, `stage_hero*.gd`, `tools/art/` | Opus 5.5 medium; high where a task spans `tools/` and `client/` |
| Screen and markers | `world_view.gd`, `overlay_*.gd`, the heist's layout, the home camera's framing | Opus 5.5 medium |
| Universe | `universe_*.gd` | Opus 5.5 medium |
| Data | `client/ext/src/lib.rs`, and `sim/` only if the spec needs it | Opus 5.5 high |

Shared files have one holder at a time, and the lead orders the tasks so: `toon_light.gdshaderinc` (the light track holds it), `world_view.gd` (the screen track holds it), `look_paint.gd` and `look_flora.gd` (the ground track holds them; the light track's `look_*.gd` does not include them), `fx_*.gd` and `law_fx*.gd` (the light track holds them, for life and effects), `creature*.gdshader*` (the light track holds them until task 3 has merged, then the actors track), `tools/art/export.mjs` and `tools/art/harness.js` (the actors track holds them; the world-models track adds its own files beside them and asks for any change), the `props/` folders under `tools/art/world/` and `client/art/world/` (the kit track holds them; the world-models track holds the rest of those two folders, and the kit track asks for any change in the shared sculpting and export code). A task that needs a change in another track's file asks for it in its hand-off. A builder whose card lacks a file it needs says so in its status file and goes on with the rest; the lead adds the file when no running task holds it.

About 50 tasks in all (estimate): eleven in the slice, and tasks of 6 to 26 hours after it.

**How the plan reaches each agent.**

- **Every art builder** reads, before it starts: [`reference/README.md`](reference/README.md) (the bar and the scoring sheet), sections 4, 5, 6, 7 and 8 of this plan, and its task card. In phase 1 the cards are in [`phase1-tasks.md`](phase1-tasks.md); task H also has [`hero-piece.md`](hero-piece.md).
- **The verifier** reads the reference and sections 4 and 8, runs the blind comparison, and scores the task's lines on the scoring sheet without reading the builder's score.
- **The lead** seeded phase 1 in its cycle 223, before the cards were on main. At its next cycle it brings each seeded task's `done_when` in line with its card in `phase1-tasks.md`, puts the reading list above and the "Rules for every art task" in each art builder's launch prompt, and tells the builders already running to read them. It does not change a card's done-when without asking the overseer in `docs/progress/requests.md`. While phase 1 runs it reads sections 6 and 12 at the start of each cycle, because the overseer writes its decisions there. Request OV-R2 in `docs/progress/requests.md` lists what the fourth adjustment asks of it.
- **The builders already running** (WM1, LL1 and M1, started in cycle 223) loaded `CLAUDE.md` before the cards existed. The overseer's session cannot message another session, so the lead tells them, at its next cycle, to read the reference, their card and, for WM1, `hero-piece.md`.
- **The verifier's result** is written down by the lead in [`audit/verdicts.md`](audit/verdicts.md), in the cycle of the review, whether the task merged or went back (section 8, step 6).
- **The lead tells the overseer** by an entry under "Overseer" in the "Open" part of `docs/progress/requests.md`, in the same cycle, when:
  - the hero piece has been reviewed, whether it passed or went back;
  - the first building of task 5 has its pictures in its audit folder;
  - task 10 is handed off, so the slice is ready to be scored;
  - it has no task it may start;
  - a card and its seeded files do not fit, and the fix would change the card's done-when.
- **The overseer** reads that section and `audit/verdicts.md` at each two-hourly check-in, and answers within one day. It writes each decision in section 12 on the day it is made.
- **The cards of later phases** are written by the overseer, on main, at these points: phase 3's when task 9 is handed off; phase 2's while task 10 runs, so that they are on main when the slice's exit is decided; phases 4, 5 and 6, each before the phase before it closes. The lead opens no task of a later phase without its card on main.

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

1. **The builder looks.** An art task is done by rendering, scoring the picture with the scoring sheet of [`reference/README.md`](reference/README.md) on the task's lines, writing what is missing, and revising, at least three rounds. The rounds' pictures are kept in the task's folder under `docs/art/3d-quality/audit/`. A builder that changes code and never looks at the result has not done the task.
2. **Before and after.** The task ships the audit pictures its work touches, rendered before (from main where it started) and after, at the same settings.
3. **The blind comparison.** The lead's verifier (Opus 5.5 at effort high, order 7) is given each pair unlabelled and in random order. For each it says which is better, names what differs, and rates the gain: none, slight, clear or large.
4. **The rule.** The task merges only if the verifier picks the "after" in every pair the task meant to change, rates the gain "clear" or "large" on the task's main picture, and finds no picture worse. A "slight" goes back to the builder with what is missing.
5. **The numbers.** The mask tool's figures (Q1, Q3 to Q6, Q11, Q12) and the `budget:` line must not get worse.
6. **The rating against the bar.** The verifier also rates the task's main picture with the scoring sheet of [`reference/README.md`](reference/README.md), on the lines the task's layer owns, without reading the builder's score: far below, below, near, or at the bar. It says what is still missing. The lead records the rating in [`audit/verdicts.md`](audit/verdicts.md) in the cycle of the review, with the blind comparison's gain and the score on each line, whether the task merged or went back. The daily audit shows it. It does not block a merge on its own: a task that takes a layer from "far below" to "below" with a clear gain still merges. It blocks the slice's exit, where every layer must be "near" or "at", and the whole heist picture at the play camera must score at least 16 of 20 with no line at 0 (D21).

Tasks that change no picture (tools, data, performance) skip steps 1 to 4 and 6. They may take at most 20% of a phase's hours.

The first plan said "no automated judge of looks", because the interface programme's judge missed its target on all eight qualities when asked to score a screen. This test asks an easier question: of two pictures of the same view, which is better, and by how much. It is a filter that stops small changes from merging as if they were large ones. It is not the bar. The bar is the owner's pictures, as the reference describes them, and the owner's eye.

The rating in step 6 is rougher still. The scoring sheet tells a flat box from a made object. It does not prove that a picture is as good as the owner's pictures. So the overseer scores the hero piece and the slice itself, decides, and shows the owner. The owner's word overrules every score.

### The owner's daily audit

Set out in [`owner-audit.md`](owner-audit.md). The overseer shows the owner each component as soon as it is ready, as its own review on the audit page (R1, R2, ...), so a day can hold several; the owner gives each review its own verdict and feedback, stored apart (the owner's order of 1 December 2026). Once a day the overseer also sums up what the 3D gained that day, with before and after pictures from the audit set, the hours spent, and what comes next. The owner gives a verdict and says what they see. The overseer records both in the owner's words and adjusts this plan; the lead follows the adjusted plan.

- **"Better", with or without notes:** the work goes on; notes become tasks or change targets.
- **"Not better" or "barely":** the overseer says the same day what will change. The next day's work is aimed at that.
- **Two such verdicts in a row on the same kind of work** (two reviews or two days): the approach changes, not only the tasks. The lead starts no new task of the kind judged. The overseer picks a different route (for example route (a) of D18, or a different composition), shows it to the owner with pictures, and goes on with it. A route that costs money, or a lower bar, is the owner's to decide.
- **No verdict on a review:** the work goes on. A phase's exit is decided by the overseer with the scoring sheet, recorded in `owner-audit.md` and shown to the owner. It does not wait for the owner's words; a later "not better" from the owner reopens it.

### The checks that stay

- `bash tools/run_checks.sh` must pass before any merge. It runs every check (`tools/check_all.sh`) on a clean copy of the commit, and passes only when the log says "All checks passed". GDScript warnings are errors.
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

| Phase | First plan (25 Nov) | First revision (1 Dec) | Second revision (1 Dec) | Why it changed in the second revision |
|---|---|---|---|---|
| 0. Measure and choose | 50 | 58.5 | 58.5 | No change; the work is done |
| 1. The target slice (was the heist pilot) | 90 | 110 | 150 | The hero piece (16); the slice's buildings and props sculpted, not assembled; painted ground |
| 2. The six realms (was ground, kit and light) | 110 | 100 | 250 | Every building kind and level, and every prop, sculpted; each realm's edge dressed |
| 3. Stealth and orders (was inside phase 1) | (inside 90) | 40 | 40 | No change |
| 4. Realm screens and universe | 90 | 70 | 70 | No change |
| 5. Characters and motion | 80 | 60 | 80 | A finish pass on characters that fall below the bar beside the new buildings |
| 6. Polish and audits | 50 | 30 | 30 | No change |
| **Total** | **470** | **about 470** | **about 680** | |

- **Why the total rises.** The first revision kept the total and aimed it better. It still built the world from plain shapes, and its bar was the design's stills. Clash of Clans level needs every building and prop made as a sculpted, painted model. That is about 210 hours more.
- **Spent so far:** phase 0, 58.5 hours of estimates (the backlog records estimates, not hours spent). No picture changed.
- **Left:** about 620 hours, of which at least 80% must go to tasks that pass the visible-jump test.
- **Tasks:** about 50 from here, against about 210 in the first plan.
- **If it overruns as the interface programme did** (24% to 56% per phase): about 770 to 970 hours left. The interface programme was planned at 187 hours and took about 272.
- **The least certain figure** is the 120 hours for the buildings of phase 2. The hero piece measures the hours one sculpted building takes, and this section is corrected from it.
- **The owner can cap the hours.** If the owner sets a limit, the overseer says what that limit buys: fewer building kinds sculpted, fewer levels, or fewer realms at the full bar.
- **When the owner sees results.** The hero piece is about 16 hours of work, and shows whether the bar can be reached. The first jump across the whole picture (shadows, colour, form, light) is tasks 2 and 3 of the slice, about 24 hours. The whole slice is about 150 hours. With four builders these are days, not weeks, but that is an estimate from one programme and not a promise.

## 11. Rules kept, and rules put to the owner

**Kept.**

- The look rules of §21.1 to §21.3: picture-book dioramas in a violet sky, chunky toy-like shapes, silhouette first, violet-tinted shadows, hand-painted textures and nothing photographic. Buildings, props and ground are shaded softly with no ink outline (D16, decided 1 December). The four-step toon ramp and the thin outline stay on the figures until task 7 decides.
- Everything is made in code. The sculpted buildings and props are code, as the characters are.
- Ruleborn's own world. The bar is a level of finish. Nothing of Clash of Clans is copied.
- The heist camera at 15 tiles, and figures at their true size (D3).
- The 3D draws only what `RulebornReplay`, `RulebornIsland` and screen state give it. Heists stay deterministic.
- Each track stays in its files. Nothing merges without the full checks.
- The owner's orders in `CLAUDE.md`: the stop switch, the cap of four builders, the models and efforts of order 7, the skills of order 8.

**Decided by the overseer on 1 December 2026, as the owner told it to. None is changed silently, and the owner's verdict overrules each.**

- "Never full-screen post-processing on the phone" (§21.2) is kept. Glow is drawn with light cards and bright paint (D12).
- The triangle and draw-call budgets of §21.3 are kept (D13).
- The Compatibility renderer is kept (D4).
- The four-step toon ramp and the ink outlines of §21.2 give way to soft painted shading on buildings, props and ground (D16). This is the one look rule that changes.
- **Still the owner's alone:** any route that costs money (bought models, a model-generation service, a human artist) and any lowering of the bar (D18).

## 12. The owner's decisions

| # | Decision | State | Default if not decided |
|---|---|---|---|
| D1 | Approve the plan and its size | Approved 25 November; revised twice on 1 December under order 9, and adjusted a third time the same day (the overseer decides; the owner's pictures). The second revision raises the size from about 470 to about 680 hours | The owner changes anything through the daily audit, and can cap the hours |
| D2 | The definition of done | **Changed by the owner's words of 1 December:** the 3D is at Clash of Clans level of finish (section 4, F1 to F13) and plays easily (Q1 to Q14), judged by the owner once a day | Adopted |
| D3 | Draw crew and guards larger, or bring the camera closer | **Decided 1 Dec 2026: no.** The owner picked "Today": true-size figures, 15-tile camera (`style-frames.md`; `CLAUDE.md` order 9) | |
| D4 | The renderer: today's (Compatibility) or Mobile | **Decided by the overseer, 1 December: today's.** The sun's shadow map gets at most 3 hours in task 2; if it does not show, shadows are drawn as soft dark flat pieces, and sculpted models carry their own. The phone trial has two runs: main once task 2 has merged, and the slice | Shadows must show either way (F1) |
| D5 | Hand the screen more of what the simulation computes | Adopted; frozen in `data-spec.md` | |
| D6 | The detection spec (`docs/design/spec/detection.md`) as what the screen must show | Treated as the target | |
| D7 | The builder cap | Four (order 3) | |
| D8 | Models and efforts | Order 7; the verifier is always Opus 5.5 at effort high | |
| D9 | The parked work: the BT track, icon batches 3 and 4 | Stays parked | |
| D10 | The owner's time | A few minutes a day for the audit; the phone trial; a short play session at the end of phases 1, 4 and 6 | Without a verdict the work goes on, and the overseer decides a phase's exit; a later "not better" reopens it |
| D11 | Move and slim the heist's panels | Allowed: layout only, the kit's components unchanged | |
| D12 | Glow (soft light round windows, lamps and effects) on the phone, against the rule "never full-screen post-processing on the phone" | **Decided by the overseer, 1 December: no full-screen pass.** Glow is drawn with light cards and bright paint | The rule of §21.2 holds |
| D13 | The triangle and draw-call budgets | **Decided by the overseer, 1 December: the budgets of §21.3 hold.** Each model has a starting budget (section 5, L3). The overseer adjusts it from the hero piece's numbers, and lowers it if the phone trial shows the phone does not hold | The room comes from simpler far figures and fewer outlines |
| D14 | Buildings and props sculpted, painted and lit in advance as the characters are, or assembled from plain shapes | **Changed by the owner's bar (1 Dec 2026):** sculpted. Assembled shapes cannot reach Clash of Clans level. The hero piece tests the route first | Sculpted |
| D15 | The slice is the bar | **The overseer decides, at the end of phase 1,** with the scoring sheet on all ten lines; it shows the owner the same day | The owner's word overrules. A "not better" on the slice stops the spread |
| D16 | Shading: the four-step toon ramp with ink outlines (§21.2), or soft painted shading as the owner's pictures show | **Decided by the overseer, 1 December: soft painted shading, no ink outline, on buildings, props and ground.** Whether figures keep their thin outline is decided by the overseer in task 7, on one picture with both | Figures keep the outline until then |
| D17 | The owner's own pictures of the bar | **Answered, 1 December:** the owner sent five pictures ("Here are the images to help"). They are not committed, because this repository is public and they show another company's game. [`reference/README.md`](reference/README.md) says what they show. Nothing is copied from them | The overseer adds the pictures only if the owner says so |
| D18 | Another route, if the hero piece falls short of the bar | **The overseer decides after the hero piece.** The routes: (a) the same sculpts, lit and rendered by an offline tool such as Blender (free; not installed here, not tried); (b) a model-generation service (it needs an account, a key and money; licence and consistency not checked); (c) models bought, or made by a human 3D artist, for the hero buildings (money; it ends "everything made in code"); (d) a lower bar. The overseer tries (a) first. **Decided 1 December, 12:20Z: the hero piece is near the bar (overseer 12 of 14, verifier 13 of 14), so the route spreads to tasks 5 and 6 with the four conditions of section 6. No other route is tried** | Routes (b) and (c), and (d), are the owner's alone: no money is spent and the bar is not lowered without the owner's word |
| D19 | The order of review, and work for a free seat (the lead's LEAD-OV1) | **Decided by the overseer, 1 December 10:10Z.** "Shadows and light first" orders the tasks that are ready in the same cycle; a ready task never waits for one that is not ready, so 3D1-SC1-screen is reviewed now. 3D1-GR1-ground starts on the free seat before shadows and light have merged, in its own files, and merges only after both, with its pictures rendered on that main. The audit set's four open notes are closed in task 10 | |
| D20 | The vault's size | **Decided by the owner's verdict, 1 December 2026** ("The objective needs to be bigger. Since the vault is the objective it seems too small"). The overseer set the measure: in task 5 the vault grows to about 1.6 times its height and width at the play camera, taller and wider than any other building of the realm, the first thing the eye finds on the heist screen. Its base stays on its tile, so the crew's lanes stay open, and heads and markers by it stay at least 80% visible (Q4). Its thrown shadow follows its new height. **Raised the same day by the owner's verdict of 13:21Z** ("it can look better like a 20/20 in your evaluation"): the vault must score 20 of 20 on the scoring sheet, lines 1 to 7 each at 2, at the play camera and at the close zoom, scored blind by the verifier; under that it goes back to WM1. Its weak lines today: line 2 (lit and shade sides of the dome) and line 5 at play size (tiles that blur) | |
| D21 | The whole scene's level, and the slice's exit | **Decided by the owner's verdict on review R2, 1 December 2026, 16:09Z** ("I think it was improved, now the screen is not with too much information, but we can do way way better. Still not even close to a 12/20 for me"). (1) Every review on the audit page shows the whole heist picture at the play camera scored by the overseer on all ten lines, beside the task's own lines; at R2 it stands at 4 of 20 (day 0: 3). (2) The slice's exit is raised: the whole heist_play picture must score at least 16 of 20 with no line at 0, scored blind by the verifier, besides every layer being near or at the bar; under that, the lead names the lines that fall short and sends their layers back to their tasks. (3) The owner's areas (size, shape, colour and materials, detail, ground) are lines 1, 2, 4, 5, 7 and 8, carried by tasks 2 to 6. The screen's leftovers (the left column and the crew's portraits over the island's lower-left edge; the home island drawn smaller) stay in phase 4 | |
| D22 | The owner's score on each review | **Decided by the owner, 1 December 2026** ("Ok then do it. But only for the future ones"), on the overseer's proposal. From review R3 on, each review asks the owner for a score from 0 to 20 on the whole screen, and on the piece itself when the review is one piece; both are optional. The overseer writes its own score into the review before asking (the whole screen on all ten lines, and the piece on its lines) and the page holds it back until the owner has saved. R1 and R2 ask none. When the owner's whole-screen score is 3 or more below the overseer's, the overseer re-scores those lines more strictly and says which in the review's entry. The slice's exit (D21) is not declared while the owner's latest whole-screen score is below 14 | |
| D23 | The data spec's cover bits, after 3D3-DT1-sight (the lead's LEAD-OV5) | **Decided by the overseer, 1 December 2026, 20:15Z.** DT1's rewording of `cover()`'s bit 2 stands: it matches the row's own source, `Grid::feature`, and renames, retypes and removes nothing. Its timing on the Heart's largest island stands too. But it leaves the bush rule (a bush hides while one crew member stands in it) to the screen, against the stealth card's "the screen reads the state and never computes it". So, as an addition under the spec's section 9, `cover()` gains bit 4, "hides now", from the cover check `noticed()` makes, moved into one pub helper; the small task 3D3-DT1-cover (2 hours, DT1's seat, after 3D3-DT1-orders) adds it, and 3D3-SM1-stealth marks hiding places from bit 4. Phase 3 grows from 40 to 42 hours | |
| D24 | What the shadow pass must beat, after four send-backs | **Decided by the overseer, 1 December 2026, 22:15Z.** 3D1-LL1-shadows went back four times (10:55Z, 12:35Z, 17:36Z, 21:05Z). Each round met the earlier points and the 15-pair comparison found a new slight loss elsewhere; at 21:05Z both losses lay outside the slice, in other realms' low light (emberreach at 19, the vault; verdant at 23), where main already draws sun shadows and the patches sit heavy and dark on them. Their tint and softness at low light is the light task's work, which re-tints every hour; fixing them twice costs a round each time. So: the shadow pass merges when the blind comparison favours it on the slice's pictures (heist_play, heist_world, heist_close, heist_dusk, realm_home, the Heart), no slice picture is worse, and the measured tolerances hold (Q3 within 0.03, budgets). A slight loss in another realm's dawn, dusk or night is recorded in `audit/verdicts.md` and moves to 3D1-LL1-light, which merges only when no realm at any hour is worse than main before the shadow pass. The final bar does not move; the owner's verdict overrules | |
| D25 | Buildings and props start before shadows and light merge | **Decided by the overseer, 2 December 2026, 00:10Z,** with the owner's order of the same hour ("I think we are stopped and we have some allowed_warning rule that is limiting productivity, fix it"; `CLAUDE.md` order 3: the cap stays at four). Every open phase 1 task waited on 3D1-LL1-shadows, sent back four times, so a free seat had nothing it could start. As with the ground task (D19), 3D1-WM1-buildings and 3D1-KT1-props start now, in their own files: the models are sculpted and painted in advance (D14), so they do not need today's light to be made. They merge only after 3D1-LL1-shadows and 3D1-LL1-light are on main, with their pictures rendered on that main and the route's conditions (plan section 6) checked there. The buildings take the fourth seat at once; the props take the next seat that frees (DT1's, after 3D3-DT1-cover). A phase 1 art task still comes before any phase 3 task for a seat | |
| D26 | The shadows after the owner's verdict on review R3, and the verifier's calibration | **Decided by the owner's verdict on R3, 2 December 2026, 01:18Z** ("Better, but not enough"; the whole screen 5 of 20, the shadows alone 14 of 20: "It is way better but: some shadows are too dark; there are places where there are random shadows that should not exist like close to the bushes; the shadows in big buildings are okay but in bushes are weird"). (1) 3D1-LL1-light, already running, also: keeps every thrown shadow and patch at least 60% as bright in gray as the lit ground beside it, tinted to the hour, never near-black, with bounced light on faces turned from the sun (ask A4); casts no patch and no shadow from grass clumps, flowers or petals, and gives bushes and hedges one soft shadow shaped like the bush, keeping the big buildings' shadows as they are (ask A5). (2) The verifier's whole-picture score ran 4 above the owner's (9 against 5; the overseer's was 6). So `reference/README.md` now holds calibration pictures with the owner's own scores, which the verifier reads before it scores a whole picture, and the slice's exit (D21) counts the lower of the verifier's and the overseer's whole-picture scores, beside the owner's (D22) | |
| D27 | Two free seats, after 3D3-SM1-stealth (the lead's LEAD-OV8 and LEAD-OV9) | **Decided by the overseer, 2 December 2026, 04:15Z.** (1) The overseer looked at 3D3-SM1-stealth's pictures: the marks read (three zones by tone, one meter and one state icon per guard, hiding places inside the zones only), but the zones are hard-edged square tiles with red outlines, which reads as a debug overlay, not as painted marks on the ground. 3D3-SM1-orders starts now, and its card also brings the stealth zones to the finish its own marks have: soft edges that follow the ground, no hard tile outlines; the hide ring told apart from the heard ripples; the open and closed eye icons told apart in gray at play size. (2) As with the buildings and props (D25), 3D1-AC1-actors starts now, in its own files, and merges only after 3D1-LL1-light is on main, with its pictures rendered on that main | |
| D28 | Three builders' questions (the lead's LEAD-OV10) | **Decided by the overseer, 2 December 2026, 06:15Z.** (1) **The kit's ink stays until its pieces are replaced.** 3D1-LL1-light's blind picks against main over all seven realms at four hours went main 22 to 6 with the kit's ink removed, and 18 to 9 for the branch with it kept: the assembled kit's plain shapes need their outline to read. D16's "no ink" is the finish of the sculpted models; the kit keeps its ink (LL1's swap `c770d21d`) until each piece is replaced by its sculpted model (3D1-WM1-buildings, 3D1-KT1-props), which have none. (2) **The vault leads in mass, not in every height.** D20's "taller than any other building" was the overseer's wording of the owner's ask, which is hierarchy ("it is the objective, it should be bigger"). The vault is the largest building by mass and footprint: at the play camera it covers at least 1.5 times the screen area of any other building; slim spires (the star well, the guardian post with its flag) may stand taller. It stays about 1.6 times its old height and width. (3) **An order preview is sure only for the current gait.** `foresee()` takes no gait, so for another gait the path is drawn in a muted unsure tone and never marked safe; no spec change now | |
| D29 | Two measures that did not fit (the lead's LEAD-OV11 and LEAD-OV12) | **Decided by the overseer, 2 December 2026, 08:15Z.** (1) **The vault's area.** The heist test's 3.0 m width stops the vault at 1.29 times the storehouse, which stands only at home, not in the heist. The vault covers at least 1.5 times the screen area of every building in the heist pictures, where it is the objective (the hearth, the garden); against the storehouse at home it is as wide as the 3.0 m test allows; the spires and the kit's kinds stay out of the comparison; every head beside it stays at least 80% seen (Q4). (2) **Figures against the ground (Q3).** The figures' thin outline fades through the ground's gray at its edge, which keeps the share near the ground's gray at 6 to 14%. That is a real loss of separation, not a fault of the measure, so Q3 stays as it is, on every pixel (under 5%). The outline's edge no longer fades through the ground's gray: a darker, tinted rim with no fade. 3D1-AC1-actors makes that change, on the outline's line in LL1's files, by an exception the lead grants once 3D1-LL1-light is on main; AC1 merges after it in any case | |
| D30 | The stealth marks, after the owner's verdict on review R4 | **Decided by the owner's verdict on R4, 2 December 2026, 09:27Z** ("Better, but not enough"; the whole screen 4 of 20, the marks alone 12 of 20; no words; the areas shape, colour and materials, animation and effects, screen and UI). The overseer reads the areas as asks for the marks (ask A6), carried by 3D3-SM1-orders beside D27's finish: soft ground-following edges; the game's painted palette instead of a flat red wash; zones that ease in and out, a meter that fills smoothly and a state swell in real time; marks legible at the play camera. The owner's whole-screen score is 2 below the overseer's 6, under D22's 3 | |
| D31 | A stated budget exception for the light task's dusk light cards | **Decided by the overseer, 2 December 2026, 10:10Z,** on the verifier's point 4 of 08:25Z ("win them back or ask the overseer for a stated exception"). 3D1-LL1-light's heist_dusk is 84,808 triangles and 90 draw calls against main's 84,742 and 89: the light cards that light windows and lamps at dusk. The overseer grants that much, at heist_dusk only (at most 100 more triangles and 1 more call than main there), since the frame stays far inside its 150 calls and a round costs hours. The verifier's points 1 (the kit's dark side), 2 (the haze), 3 (a clear gain on heist_play) and 5 (the colour tests must run headless, or the gap is said plainly) still block | |
| D32 | The video audit, and the lead's LEAD-OV13 | **Decided by the overseer, 7 December 2026,** at the owner's restart ("Restart now, audit in plan"). (1) The audit's world findings go where the fifth adjustment's table puts them; its corrections stand before any fix. (2) **LEAD-OV13 (1): the rule binds.** "Clear or large on the main picture" holds for a marker task too, and a marker task's main picture must show its marks at work. 3D3-SM1-orders stays merged; **3D3-SM1-finish opens now**, and its heist_play shows an aimed order and an alarm step, so the gain can be seen. (3) LEAD-OV13 (2): one `foresee()` per tile crossed stands. (4) LEAD-OV13 (3): SM1's free seat takes 3D3-SM1-finish, with the audit's three world items added to its card. |
| D33 | Where the alarm's cause comes from (SM1-R7), and when 3D3-SM1-orders is shown to the owner | **Decided by the overseer, 8 December 2026, 00:10Z.** (1) **SM1-R7's default stands, read-only.** SM1 adds a read-only `alarm_steps()` to the extension (each alarm step's tick, kind and source: the guard or ward that raised it) and its row in [`data-spec.md`](data-spec.md), both as lead exceptions at the merge. It reads what the simulation already holds: it changes no replay byte, no checksum, no step order and nothing under `sim/`. If the cause cannot be read without changing `sim/`, SM1 stops that item, says so under "Overseer" in `requests.md`, and the overseer decides; the rest of the card goes on. (2) **3D3-SM1-orders is shown with 3D3-SM1-finish, as one review.** It merged at the stop with its main picture rated "slight", and 3D3-SM1-finish redraws the same marks; the owner sees the marks once, finished, as review R5. |
| D34 | The light task held behind three "slight" reviews (the lead's LEAD-OV15) | **Decided by the overseer, 8 December 2026, 06:10Z.** 3D1-LL1-light went back on 2 December 08:25Z and 8 December 04:05Z, each time "slight" on heist_play, and four builders wait on it by D25. (1) **The buildings and props stop waiting.** D25's "merge only after 3D1-LL1-light" is lifted: 3D1-WM1-buildings, 3D1-KT1-props, 3D1-GR1-ground and 3D1-AC1-actors may each merge on main's light as it stands, as soon as it is ready, each rated by its own blind comparison against main (clear or large on its main picture, no picture worse) and its own card. A ready task never waits for one that is not ready (D19). (2) **The light is tuned on the new world.** LL1 goes on with M107 now. If its next review is "slight" again, the light task pauses there and reopens only after the buildings and props have merged, rebased on that main and judged on it: light tuned to placeholder models cannot show its gain. Its main picture stays heist_play; heist_dusk and realm_home do not replace it. (3) **The `ease_ground` lines** in `world_view.gd` and `stage_town.gd` are granted at the merge if they stay minimal and each is named in LL1's handoff. |
| D35 | The actors' rim, and the free seat (the lead's LEAD-OV17 and LEAD-OV18) | **Decided by the overseer, 8 December 2026, 10:15Z.** (1) **LEAD-OV17: option (a).** The lead grants 3D1-AC1-actors D29's darker tinted rim now, as one line in LL1's files; LL1 keeps it when it rebases. AC1 finishes Q3 under 5% on every figure. Rule 6 stands: AC1 wins back its extra draw calls (the three scarves in fewer draws); no budget exception. (2) **LEAD-OV18: the light task reopens now on its defects only.** M109's three blocking points are defects, not tuning: the halo at the house walls (the shadow patches' shader built in code, which `ease_ground` skips, and the full-alpha full-shade ring), the bloom on the figures, and the pale diamond on the pond. A fresh LL1 at effort high fixes those three in the free seat, leaving AC1's rim line as it lands, with no look tuning. Its review waits until 3D1-WM1-buildings has merged and it has rebased on that main (D34 (2) stands for the look). |
| D36 | The owner's verdict on review R5 | **Decided by the owner's verdict on R5, 8 December 2026, 10:20Z** ("Better, but not enough"; the whole screen 4 of 20, the stealth marks alone 15 of 20; no words; the areas light and shadow, animation and effects, screen and UI). The marks rose from 12 to 15 on the owner's own score; the whole screen stays at 4 because nothing behind the marks changed. (1) **3D3-SM1-polish** (`phase3-tasks.md`) carries ask A7: the full-screen red frame becomes a softer glow at the alarm panel and the cause's spot; the capture's burst and callout and the alarm step's ping read at the play camera and move smoothly; a "found" step sits where the guard found the body. It takes the next free seat (the cap of four holds). (2) Light and shadow in the scene behind the marks stays with the light task (A4, A5; D34, D35). |
| D37 | The owner's verdict on review R6 | **Decided by the owner's verdict on R6, 8 December 2026, 10:22Z** ("Better, but not enough"; the whole screen 5 of 20, the props alone 13 of 20; no words, no areas). The whole screen rose for the first time since R2 (4 to 5). With no words, the overseer reads the verdict as the weak points it named on R6 (ask A8). **3D1-KT1-polish** (`phase1-tasks.md`) carries them: the boulder reads as stone, the canopies painted not smeared, no dark shard at tree feet, and a gain close up. It takes a seat after 3D3-SM1-polish, within the cap of four. |
| D38 | The buildings held by the vault's last three points | **Decided by the overseer, 8 December 2026, 18:10Z.** 3D1-WM1-buildings went back twice (10:55Z and 15:50Z). At 15:50Z every blind pair went to the branch (play, world and close clear; dusk and home slight), nothing worse overall, the whole heist picture 9 of 20 against main's 6, and the vault 17 of 20 at play and at close, up from 13 and 14. Only the vault's 20 of 20 (D20, the owner's R1) holds the merge, and the light's review (D35) waits on it. (1) **The bar stays; its timing changes.** The vault's 20 of 20 is still required, now **before the slice exits** (3D1-M1-slice) rather than before the buildings merge. 3D1-WM1-buildings merges on its next review if its other blocking points are met (the budget no worse than main, the mask pass, the house no murkier than main's at dusk and home), with the vault as it stands. (2) **3D1-WM1-vault** (`phase1-tasks.md`) takes the vault from 17 to 20 of 20 at play and at close, WM1 in its own seat right after. (3) The owner sees the buildings as review R7 and may overrule this: if the owner wants the vault at 20 of 20 before anything else merges, D20's old timing returns. |
| D39 | The owner's verdict on review R7, and a change of approach for the ground | **Decided by the owner's verdict on R7, 8 December 2026, 20:31Z** ("Better, but not enough"; the whole screen 5 of 20, the buildings alone 14 of 20; areas size, shape, light, detail, ground, characters, screen; "The lamp posts are weird, some shadows are not good enough, the buildings do not match the quality of Clash Of Clans. There is lack of detail on everything: for example, the ground looks like a green screen"). (1) **D22 applies:** the owner's whole screen is 3 below the overseer's 8; the overseer re-scores lines 5 (three sizes of detail) and 8 (ground) to 0: 6 of 20, and scores detail and ground more strictly from now on. (2) **The ground changes approach (A12).** Two send-backs with "slight" gains came from stamps on a flat colour. 3D1-GR1-ground's card gains a bullet: no large area reads as one flat colour at the play camera; a painted ground with several hues and value steps, grass strokes and tufts at play size, dirt and wear on paths and at building feet, small scattered detail in clumps. The verifier answers "does any large area read as a flat colour?" in its verdict. GR1 moves to effort high (order 7: earlier sessions failed review). (3) **The buildings and the lamp posts (A9, A11)** join 3D1-WM1-vault: the house as well as the vault reaches lines 4 and 5 at play size, and the posts with a light are remade. (4) **Shadows (A10)** join the light task's blocking points. (5) Characters (the owner's area) stay with 3D1-AC1-actors. |
| D40 | Real form, not paint | **Decided by the owner, 14 December 2026, in the chat of the overseer session** ("on that option we should go more detail, in code with effort enough you can do anything. For example make the inclines of the spots between rocks in the vault look actually like it in a cartoonish way, and not look like a painted screen"). The overseer agrees: after 3D1-GR1-ground the ground is still a nearly flat plane with relief painted on it; its terraces rise 0.24 units (`TERRACE`, `island_builder.gd`) and vanish at the play camera, rocks sit on it as separate lumps and the path stones are painted ovals. (1) **The rule, for every art task from now on:** whatever should read as relief is modelled geometry that catches its own light and casts its own shadow; paint only colours it. A slope, a terrace, a crevice, a raised stone or a rock's foot is never only a darker stroke. (2) **The ground:** a new card, **3D1-GR1-relief** (`phase1-tasks.md`): chunky cartoon terraces and slopes, rock outcrops that grow out of the ground with real slopes and crevices between them (round the vault first), raised path stones, a chunky cliff edge, tufts as geometry where they read, and darkening baked into crevices and feet. (3) **The play grid keeps its rules:** walkable tiles keep their heights (a test) and stay quiet (Q5); relief inside the grid is on blocked tiles, round the buildings' feet and as surface form a few centimetres high, never something that hides a unit. (4) **The budget holds (rule 6):** the relief is merged or instanced so draw calls do not rise; triangles may rise within rule 6's phone budget. (5) 3D1-WM1-vault, 3D1-KT1-polish and 3D1-AC1-actors follow (1) in their next rounds; the verifier asks "is any relief only painted?" in each art verdict. (6) Phase 1 grows by the card's 24 hours. (7) The same day the owner put the card on GR1's seat ("Yes, put the relief task on the seat"). |
| D41 | The vault's budget and the home's triangles (the lead's LEAD-OV23) | **Decided by the overseer, 15 December 2026.** (1) **The vault's own `FULL` budget rises to at most 2,950 triangles and 0.40 MiB,** as WM1 asks. The vault is the hero piece and the screen's centre, and D40's relief is geometry; at 1,800 it fails its own relief and rock-foot tests. Every other building keeps 1,800 / 700 and 0.35 MiB. No relief bar gives way. (2) **WM1-R25** (the vault's part caps) is read inside that 2,950. (3) **The heist's 60,000 mesh triangles (rule 6) is the hard bar** and is measured on the combined main: whichever of 3D1-WM1-vault and 3D1-GR1-relief merges second keeps the heist at or under 60,000 with the other merged. If it does not fit, the triangles come out of the relief outside the play grid (far banks and shore), never out of the vault. (4) **The home sets no new cap.** WM1-R18 is WM1's own delta: 3D1-WM1-vault may add to realm_home at most what the vault's raise adds (about 1,150 triangles) over main as it stands at its review, with GR1's relief merged or not. The phone trial (D13) can still lower any of this. |
| D42 | Grass that stands up (the owner on R8) | **Decided by the overseer, 15 December 2026, from the owner's verdict on R8** ("What you did was in the right direction but the grass still looks stuck to the ground with some more volume than before and also not uniform"; ask A13). The grass becomes chunky clumps that stand off the ground, with lit tips, darker bases and a contact shade, in one even style across the field; painted strokes stay only as colour beneath. The card is 3D1-GR1-grass in `phase1-tasks.md` (16 hours). It goes on GR1's seat only when the owner fills the seat (order 10); until then it waits. The budget holds: 60,000 on heist_play with at least 300 spare, any cut taken from the relief outside the play grid (D41). |
| D43 | A gain the owner can see (the owner on R9) | **Decided by the overseer, 15 December 2026, from the owner's verdict on R9** ("The ground still does not look better than in R8"; ask A13). The relief's blind test was clear on six pictures, yet the owner saw no gain at the play camera. For the ground's next task, 3D1-GR1-grass, the blind gain is judged on heist_play at phone size (540 by 1170) against R9's heist_play, the picture the owner scored; a gain seen only close up or in a crop does not count, and the review shows the play camera pair first. |

## 13. Risks

| Risk | What the plan does |
|---|---|
| The work still improves each thing only a little | The visible-jump test stops a small change from merging; the daily audit shows the owner within a day; two "not better" verdicts change the approach |
| Shadows cannot be made to show on today's renderer | Task 2 draws them instead: soft dark flat pieces under each object, and the sculpted models carry their own (D4). F1 is not dropped |
| Models sculpted in code by agents cannot reach Clash of Clans level | Nobody knows yet. The hero piece shows it within about 16 hours of work, before the route is spread. If it falls short, the overseer tries the free route (a) of D18; money or a lower bar goes to the owner |
| The verifier cannot judge "Clash of Clans level" | Its rating is an aid, not the bar. The scoring sheet written from the owner's pictures (D17) sharpens it. The overseer scores the hero piece and the slice, and the owner's word overrules |
| Sculpted, textured models cost more triangles, memory and draw calls than plain shapes | Shared texture sheets and instancing; simpler models at distance; a budget per model (D13), lowered if the phone trial says so |
| The world's finish outruns the characters', or their toon look clashes with it | Task 7 shows the figures with and without their outline on the softly shaded world, and the overseer picks (D16); phase 5 has a finish pass |
| A builder cannot judge its own picture | Three rounds of render-and-look against section 4's reference are part of the task; the blind comparison and the owner's eye sit after it |
| The pictures here come from a software renderer, and a phone may look different | A phone build at the shadow task and one at the end of the slice; the owner's trial reports on them |
| Richer art breaks the budgets | Nearly half the heist's triangles are figures 80 pixels tall, and a third of the drawing is outlines: both are cut first. Then D13 on phone numbers |
| Denser ground makes the heist harder to read | Q3, Q5 and the find-it test run on every candidate; walkable tiles stay quiet |
| The hours overrun | The expected range is stated; the hero piece measures the real rate; the slice proves the bar before the larger spend; the owner can cap the hours |
| The owner has no time on a given day | The work goes on. The overseer decides the exit and records it; the owner's later verdict can reopen it |
| Moving the panels breaks interface checks | Layout only; text at 200% and high contrast re-checked on every candidate |

## 14. What was not checked

- **Why the shadows do not show.** The code that should draw them was read and the baseline gives two leads (section 3); the cause was not found. It is the slice's task 2.
- **The frame time on a real phone.** It needs a device and the owner's trial.
- **Whether light cards give enough glow.** No full-screen glow is used (D12). Task 3 shows what light cards and bright paint give.
- **Whether sculpting in code reaches Clash of Clans level.** Not known. The characters show the route makes good models; no building has been made by it. The hero piece is the test.
- **How long the sculpted route takes for a building.** The hero piece measures it. Phase 2's 120 hours for buildings rest on a guess of about 7 hours a kind.
- **Clash of Clans itself.** The overseer looked at the five pictures the owner sent on 1 December, and at no others. How its art is made is stated only as far as is publicly known.
- **The other routes of D18.** None was tried. Blender is not installed in this session's container.
- **Other realms.** The stills here are from one realm. Phase 0's baseline measured the rest; nobody has judged their finish.
- **The hours.** They are estimates. The backlog records no hours actually spent.
- **Nothing in this revision was rendered.** It rests on the stills of 25 November, phase 0's style frames and a reading of the code. The audit set's day 0 is the first new picture.
- **The published page of 25 November** shows the first plan and is out of date.
