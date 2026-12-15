# The owner's daily audit of the 3D

The owner asked for this document on 1 December 2026, in the chat of the overseer session: "Maybe we should develop a document where in this chat you reports to me and I audit the quality improvements once a day. Based on my feedback the plan adjusts". It is `CLAUDE.md` order 9.

The overseer shows the owner each component of the 3D as soon as it is ready, and once a day sums up what the 3D gained that day. The owner says whether it is better. The plan ([`plan.md`](plan.md)) changes with what the owner says, and the lead follows the changed plan.

**One review per component, several a day.** On 1 December 2026 the owner ordered, in the chat of the overseer session: "Let's make it so the audit can support more than one response per day, you can ask me as you go and then store each response evaluation and feedback separately, I would do per each component you develop". So the audit is held per review, not per day. Each component the overseer develops (a building, the shadow pass, the ground, a character) is its own review, R1, R2 and on, with its own pictures, its own verdict and edits, its own feedback and its own asks. A day can hold any number of reviews.

## How it works

1. **Asking as it goes.** When a component is ready to judge (its task passed the verifier, or the overseer has pictures of a step worth judging), the overseer adds it as a new review to [`audit/page/reviews.json`](audit/page/reviews.json), rebuilds and republishes the audit page, and asks the owner in the chat of the overseer session, with the page's link to that review (`#r-R2`). It does not wait for the day's report. Each review shows the whole heist picture at the play camera scored on all ten lines by the overseer, beside the task's own lines (D21), so the owner sees the distance to the bar each time. From R3 on, each review also asks the owner for a score from 0 to 20 on the whole screen, and on the piece when the review is one piece (D22). The overseer's score is written into the review before it is asked, and the page shows it only once the owner has saved theirs.
2. **The pictures.** Each review shows the pictures the component changed, before and after, from the audit set (below): the same views, rendered the same way. The pictures are kept under `docs/art/3d-quality/audit/`, in the task's folder.
3. **The owner's verdict, one per review.** The owner picks a verdict on the review's page ("Good, keep going", "Better, but not enough", "Not better" or "Change direction", with feedback in their own words), or answers in the chat itself. Only the owner can save a verdict on the page. **One verdict per review, then edits.** After the first save the choice is locked; the owner can then press Edit and save a change. The page keeps every version in that review's history (the first verdict and each edit, with its time), stored apart from every other review's (`verdicts/<review>` in the page's database), and each save also reaches the overseer as a comment naming the review and the component, so nothing waits for a check-in. The page opens on the oldest review still waiting, and lists every review with its state. **How it reaches the agents.** The overseer records each version in [`audit/owner-verdicts.json`](audit/owner-verdicts.json), with its review, word for word and with its time, and splits what it asks for into asks; `audit/page/ledger.py render` writes the digest, [`owner-feedback.md`](owner-feedback.md). It copies the words under the day's entry here too, under the review's heading; changes the plan or the cards the same day if the feedback asks for it, recording the decision in the plan's section 12; and adds an entry under "Lead" in `docs/progress/requests.md` saying what changed. The lead acts on it at its next cycle and passes it to the builders it concerns. The page's source is [`audit/page/`](audit/page/): `reviews.json` holds each review, `template.html` the page, `build_page.py` builds the page from them, and `ledger.py` checks the ledger against the reviews.
4. **The day's report.** Once a day the overseer sums up in the chat what the 3D gained that day, and records it here as a dated entry, newest first: the day's reviews and their verdicts, what merged, and any component not yet shown.
5. **The adjustment.** The overseer writes under the same entry what changes in the plan because of each verdict, and makes that change in `plan.md` the same day. The lead reads both.

**When the report comes.** Reviews come as components are ready. A scheduled check-in (`trig_01XKZCMfkPcD6dazT1JdyWRj`) wakes the overseer session once a day at 18:47 UTC for the day's report. The owner can ask for another time, or for a report at once, in the chat. While the program is stopped (`CLAUDE.md` order 1) there is no report.

**What a verdict does** (plan, section 8):

| The owner says | What happens |
|---|---|
| Better | The work goes on. Any notes become tasks or change targets |
| Not better, or barely | The overseer says the same day what will change; the next day's work is aimed at that |
| Not better, twice in a row on the same kind of work (two reviews or two days) | The approach changes, not only the tasks. The lead starts no new task of the kind judged. The overseer picks a different route, shows it to the owner with pictures, and goes on with it. A route that costs money, or a lower bar, is the owner's to decide |
| No verdict on a review that day | The work goes on. The overseer decides a phase's exit with the scoring sheet ([`reference/README.md`](reference/README.md)), records it here and shows the owner. A later "not better" reopens it |

**What a report must not do.** It does not call a change an improvement unless the picture shows it. Where a day changed no picture, the entry says so in its first line and says why.

## The audit set

The fixed pictures. The first task of the plan's phase 1 builds the script that renders them and stores day 0.

| # | Picture | What the owner judges on it |
|---|---|---|
| 1 | The heist at the play camera, with panels | The picture the player sees |
| 2 | The same, panels hidden | The world alone |
| 3 | The heist at the close zoom, panels hidden | Finish up close: buildings, ground, figures |
| 4 | The heist at dusk | Light, windows, lamps |
| 5 | The same realm at home | Composition and density |
| 6 | The universe map | Whether the islands read as places |
| 7 | A character screen | The character, large and well lit |
| 8 | The builder | How a realm screen frames its island |

Short clips join the set when the motion work starts: a sneak, a walk, a run, the vault opening.

## What each entry holds

```
## <date>: day <n>

**In one line:** what the 3D gained today, or "no picture changed today" and why.

**Merged today:** each task, with the gain the blind comparison rated (clear or large).

**Reviews today:** each component shown to the owner, by its review (R1, R2, ...), with its pictures before and after.

**Hours:** estimated hours merged today and since day 0; the share that changed a picture.

**Numbers:** the plan's measures that moved (shadows, figure separation, world share, triangles, draw calls).

**Not done, or went wrong:** tasks sent back, and why.

**Next:** what tomorrow's picture should show.

**The owner's verdicts (<date>):** under each review's heading, the owner's words and each edit, with its time.

**What changes in the plan:** the adjustments made because of each verdict, by review.
```

## Entries

### 15 December 2026: the day's report (18:55Z)

**In one line:** the ground's relief merged and changed the heist picture (real slopes, rocks and crevices where there was flat paint); the vault went back twice and is under the lead's review again now.

- **Merged since the last report:** 3D1-GR1-ground (6b866116, 14 December; review R8, shown late, on 15 December at 08:50Z) and 3D1-GR1-relief (1882a3d3, 09:05Z; blind clear on six pictures, the verifier 10 of 20, D40 met; review R9, 10:10Z).
- **Pictures, day 0 beside today:** heist_play [day 0](audit/2026-12-15/heist_play_day0.jpg) and [today](audit/2026-12-15/heist_play.jpg); heist_close [day 0](audit/2026-12-15/heist_close_day0.jpg) and [today](audit/2026-12-15/heist_close.jpg); realm_home [day 0](audit/2026-12-15/realm_home_day0.jpg) and [today](audit/2026-12-15/realm_home.jpg). Taken from the relief's merged round (`audit/3D1-GR1-relief/round5/`), which is main at 1882a3d3 for these views; nothing that changes a picture has merged since.
- **What changed in the pictures:** the ground is no longer one flat green: painted hues, tufts, worn paths and building feet (the ground), then rock outcrops, slopes and crevices that catch light and cast shadow round the vault (the relief).
- **The numbers that moved:** the heist frame at 58,932 triangles of the 60,000 budget after the relief (1,068 spare). The overseer's whole-screen score: 7 of 20 (R8 and R9; the owner's last was 5 on R7).
- **Sent back or went wrong:** 3D1-WM1-vault twice (23:55Z on 14 December; 13:00Z today, M138: no gain on the main picture, the painted joints on main read crisper than the modelled blocks, the rock foot a pale slab; WM1-R28 granted). 3D1-GR1-relief once (03:30Z) before it merged. The overseer showed the ground's review late (R8, a day after its merge); each merged chunk is now shown as its own review as soon as it merges.
- **The seats:** GR1's seat is empty since the relief merged (order 10); WM1 is on the vault. Whether to fill GR1's seat is the owner's call.
- **After the report (19:10Z):** 3D1-WM1-vault went back a third time (M139). The main picture still went to main, slight; the vault 14.3 of 20 at play; the dome's ribs and courses are paint only and the foot reads as slabs (D40 not met); the heist budget test failed at 60,013 triangles. D39's house and lamp posts are met.
- **What tomorrow's picture should show:** the vault (3D1-WM1-vault, on M139), as review R10 if it merges.
- **The day's verdicts:** R8 and R9 below, both better but not enough, the whole screen 5 each.

**Review R8, the ground, 15 December 2026, 08:50Z** (shown a day after its merge):

- 3D1-GR1-ground merged at 6b866116 (14 December). Pictures: `audit/buildings/final/after/` against `audit/ground/round23/` (heist_play, its close crop, realm_home).
- **The owner's verdict** (saved on the page at 20:07:46Z): **Better, but not enough.** Score, the whole screen: 5 of 20. Score, the ground alone: 14 of 20. "What you did was in the right direction but the grass still looks stuck to the ground with some more volume than before and also not uniform"
- Scores side by side: whole screen, the owner 5 and the overseer 7 (inside D22's margin); the ground, the owner 14 and the overseer 9.
- **The owner's edit** (20:07:59Z, 13 seconds later): the ground alone from 14 to **10 of 20**; the verdict, the whole screen and the words unchanged. The ground now: the owner 10, the overseer 9.

**What changes in the plan after the owner's verdict on review R8** (D42): the grass stands up as chunky clumps with lit tips, dark bases and a contact shade, in one even style across the field (ask A13). Card 3D1-GR1-grass, 16 hours; it waits for the owner's word on GR1's seat (order 10).

**Review R9, the ground's relief, 15 December 2026, 10:10Z:**

- 3D1-GR1-relief merged at 1882a3d3 (09:05Z), on its second review. Pictures: `audit/3D1-GR1-relief/before/` against `audit/3D1-GR1-relief/round5/` (heist_close, heist_play, realm_home).
- The verifier's blind test: clear on all six pictures, nothing worse; whole picture 10 of 20; D40 met (terraces, path stones and tufts are geometry).
- **The owner's verdict** (saved on the page at 20:08:53Z): **Better, but not enough.** Score, the whole screen: 5 of 20. Score, the ground alone: 10 of 20. "The ground still does not look better than in R8"
- Scores side by side: whole screen, the owner 5 and the overseer 7 (inside D22's margin); the ground, the owner 10 and the verifier 10.

**What changes in the plan after the owner's verdict on review R9** (D43): the verifier's "clear" on six pictures did not match the owner's eye, who saw no gain over R8. For the ground's next task (3D1-GR1-grass, ask A13) the gain is judged at the play camera at phone size (540 by 1170), against R9's heist_play, the picture the owner scored; a gain seen only close up or in a crop does not count. The review shows the play camera pair first.

### 8 December 2026: the day's report (18:55Z)

**In one line:** two components merged and changed the heist picture (the finished stealth marks with the alarm's cause and a capture, and the painted props); the buildings, ground, actors and light all went back at least once, so the scene's models, ground and light are still the old ones.

- **Merged today:** 3D3-SM1-finish (4d361793, 07:12Z; blind clear on heist_play, nothing worse; review R5) and 3D1-KT1-props (7b5e9b8f, 09:45Z; blind clear at the play camera, wide, dusk and home, slight close up; review R6).
- **Pictures, day 0 beside today:** heist_play [day 0](audit/2026-12-08/heist_play_day0.jpg) and [today](audit/2026-12-08/heist_play.jpg); heist_close [day 0](audit/2026-12-08/heist_close_day0.jpg) and [today](audit/2026-12-08/heist_close.jpg); realm_home [day 0](audit/2026-12-08/realm_home_day0.jpg) and [today](audit/2026-12-08/realm_home.jpg). Rendered from main at 21b9c9c3.
- **What changed in the pictures:** the guard's zones and the order path on the ground, the alarm step's ping and pulse, the capture callout; fuller, painted trees, bushes and boulders. The red frame at an alarm step is new and loud (A7 takes it out).
- **Hours:** 19 merged today (3 and 16), all of which changed a picture; about 65 hours of art tasks since day 0.
- **The numbers that moved:** the heist frame from 155,798 to 163,174 triangles and from 140 to 144 draw calls (stealth overlay and props), within the budget. The overseer's whole-screen score: 7 of 20 (day 0: 3).
- **Sent back or went wrong:** 3D1-LL1-light twice (slight, then worse than main; paused by D34, reopened on its three defects by D35); 3D3-SM1-finish once (merged on its second round); 3D1-WM1-buildings, 3D1-AC1-actors and 3D1-GR1-ground twice each. Lead cycle 287 stopped on a permission prompt with the merge lock held for two hours; cycle 288 cleared it. The overseer pushed once during a merge lock (10:22Z) and now checks `ledger.py pushable` before every push.
- **What tomorrow's picture should show:** the sculpted buildings with the bigger vault (D38: the vault's 20 of 20 now holds the slice's exit, not the buildings' merge), then the light's review on them.
- **The day's verdicts:** R5, better but not enough, the whole screen 4 and the marks 15 (A7, D36: 3D3-SM1-polish); R6, better but not enough, the whole screen 5 and the props 13 (A8, D37: 3D1-KT1-polish). The owner's whole screen rose from 4 to 5 for the first time since R2; the overseer's is 2 above it, inside D22's margin.

### 8 December 2026

**Review R7, the buildings, 8 December 2026, 20:15Z** (asked in the chat at the overseer's check-in):

- 3D1-WM1-buildings merged at fb8e52d6 (20:00Z), on its third review. Pictures: `audit/buildings/final/before/` against `audit/buildings/final/after/` (heist_play, heist_close, heist_dusk, realm_home).
- The verifier's blind test: clear at the play camera, wide, close and dusk; slight at home; nothing worse. Whole picture 9 of 20; the vault 17 of 20 at play and close.
- What it is not: the dome hides the drum at play size, no plinth, the house darker at dusk; at home only the vault and hearth change much.
- The overseer's decision: kept. The vault's 20 of 20 moves to 3D1-WM1-vault, before the slice ends (D38); the owner may overrule.
- **The owner's verdict** (saved on the page at 20:31:33Z): **Better, but not enough.** About: size and hierarchy, shape, light and shadow, detail, ground, characters, screen and UI. Score, the whole screen: 5 of 20. Score, the buildings alone: 14 of 20. "The lamp posts are weird, some shadows are not good enough, the buildings do not match the quality of Clash Of Clans. There is lack of detail on everything: for example, the ground looks like a green screen"
- Scores side by side: whole screen, the owner 5 and the overseer 8; the buildings, the owner 14 and the overseer 13. The gap of 3 on the whole screen brings D22: the overseer re-scores lines 5 (three sizes of detail) and 8 (ground) to 0, 6 of 20.

**What changes in the plan after the owner's verdict on review R7** (D39): the ground changes approach (no flat colour at the play camera, painted hues, tufts, wear, scattered detail; A12; GR1 at effort high); 3D1-WM1-vault also takes the house to the bar's materials and detail and remakes the lamp posts (A9, A11); shadows good enough everywhere join the light task (A10). The owner did not overrule D38. Request OV-R22 to the lead.

**Review R6, the props, 8 December 2026, 10:15Z** (asked in the chat at the overseer's check-in):

- 3D1-KT1-props merged at 7b5e9b8f (09:45Z). Pictures: `audit/props/before/` against `audit/props/after/` (heist_play, heist_close, realm_home).
- The verifier's blind test: clear at the play camera, the wide view, dusk and home; slight close up; nothing worse; whole picture 8 of 20.
- What it is not: the boulder's paint reads as a turtle shell, some canopies look smeared, a dark shard shows at some tree bases; the buildings, ground and light are unchanged.
- The overseer's decision: kept.
- **The owner's verdict** (saved on the page at 10:22:30Z): **Better, but not enough.** Score, the whole screen: 5 of 20. Score, the props alone: 13 of 20. No words, no areas.
- Scores side by side: whole screen, the owner 5 and the overseer 7; the props, the owner 13 and the overseer 10. The whole screen rose for the first time since R2.

**What changes in the plan after the owner's verdict on review R6** (D37): 3D1-KT1-polish opens (ask A8): the boulder reads as stone, the canopies painted, no dark shard at tree feet, a gain close up. Request OV-R20 to the lead.

**Review R5, the stealth marks finished, 8 December 2026, 08:20Z** (asked in the chat at the overseer's check-in; 3D3-SM1-orders and 3D3-SM1-finish shown as one review, D33):

- 3D3-SM1-orders merged at fd612638 (2 December) and 3D3-SM1-finish at 4d361793 (8 December, 07:12Z). Pictures: `audit/3D3-SM1-orders/before_heist_play.jpg` against `audit/3D3-SM1-finish/after_heist_play.jpg`; the close zoom and an order preview; clips of the alarm's ping and of a capture in `audit/3D3-SM1-finish/`.
- The verifier's blind test: play camera clear, close zoom slight, nothing worse; whole picture 9 of 20.
- What it is not: the red frame at an alarm step is loud; the capture callout and burst are small at the play camera; the models, ground and light behind the marks are unchanged.
- The overseer's decision: kept. The owner's R4 areas (shape, colour, motion, screen) and the video audit's three world items are what these tasks answered.
- **The owner's verdict** (saved on the page at 10:20:48Z): **Better, but not enough.** About: light and shadow, animation and effects, screen and UI. Score, the whole screen: 4 of 20. Score, the stealth marks alone: 15 of 20. No words.
- Scores side by side: whole screen, the owner 4 and the overseer 6; the marks, the owner 15 and the overseer 11.

**What changes in the plan after the owner's verdict on review R5** (D36): 3D3-SM1-polish opens (ask A7): a softer alarm glow in place of the full-screen red frame, a capture and ping that read at the play camera, a "found" step at the right spot. Light and shadow behind the marks stays with the light task (A4, A5). Request OV-R19 to the lead.

### 2 December 2026

**Review R3, the shadows, 01:14Z** (asked in the chat; the first review that asks the owner's score, D22):

- 3D1-LL1-shadows merged at b4cdf494 (01:00Z), after four send-backs, judged by what D24 sets: the verifier chose the after picture in 5 of 5 blind slice pairs (heist_play, heist_world, heist_dusk and realm_home clear; heist_close large), none worse. Pictures: `audit/shadows/verifier-248/`, before and after of each.
- What changed: every building, tree, prop and figure has a soft dark patch under it and throws a shadow, at every hour and in every realm. Things stand on the ground instead of floating. The models, the ground's paint and the colours are as before.
- Still weak: the house's shade side is a heavy indigo and faces turned from the sun can go nearly black (no bounced light yet); muddy patches under the grass clumps; the crew's shadows hide under their rings; night and dusk in two other realms still too dark (the light task's, D24); the home screen at 164 draw calls, over the phone's 150.
- The overseer's decision: kept. The weak points are the light task's, which started at once on the same seat and cannot merge until the night and dusk shadows are fixed.
- The scores (held back on the page until the owner saves, D22): the overseer's are in `audit/page/reviews.json`; the verifier's whole-picture score is in `audit/verdicts.md`.
- **The owner's verdict** (saved on the page at 01:18:05Z): **Better, but not enough.** Score: the whole screen **5 of 20**; the shadows alone **14 of 20**. "It is way better but:
  - General: some shadows are too dark
  - there are places where there are random shadows that should not exist like close to the bushes
  - the shadows in big buildings are okay but in bushes are weird"
- **The scores side by side:** the whole screen, the owner 5, the overseer 6, the verifier 9; the shadows alone, the owner 14, the overseer 10. The overseer is within 1 of the owner (D22 asks for a stricter re-score from 3); the verifier is 4 above.

**What changes in the plan after the owner's verdict on review R3** (done the same hour; plan, section 12, D26):

- The light task, already running, also makes the shadows lighter: in gray at least 60% as bright as the lit ground beside them, tinted, never near-black, with bounced light on shade faces (ask A4).
- No stray shadows: grass clumps, flowers and petals cast nothing; bushes and hedges throw one soft shadow shaped like the bush; the big buildings keep theirs (ask A5).
- The verifier is calibrated on the owner's eye: `reference/README.md` now holds the R3 picture with the owner's 5 of 20, and the slice's exit counts the lower of the verifier's and the overseer's whole-picture scores, beside the owner's.
- The lead has request OV-R9, for LL1 and the verifier.

**Review R4, the stealth marks, 04:20Z** (asked in the chat):

- 3D3-SM1-stealth merged at 9cbd538a (02:26Z), phase 3. The verifier's blind call: clear at the close zoom, borderline clear at the play camera, none worse; line 9 at 1 of 2. Pictures: `audit/3D3-SM1-stealth/`.
- What changed: the chosen guard shows three zones on the ground by tone, each guard one meter and one state icon, hiding places only inside the zones.
- Still weak: the zones are hard-edged square tiles with red outlines, a debug look; the hide ring looks like the heard ripples; the open and closed eye icons are hard to tell apart in gray; the marks are small at the play camera.
- The overseer's decision (D27): kept. 3D3-SM1-orders, which starts now, brings every ground mark, these zones included, to soft edges that follow the ground, and fixes the ring and icon confusions. The other free seat takes 3D1-AC1-actors now, merging after the light task.
- The scores (held back on the page until the owner saves): the overseer's in `audit/page/reviews.json`.
- **The owner's verdict** (saved on the page at 09:27:36Z): **Better, but not enough.** Score: the whole screen **4 of 20**; the marks alone **12 of 20**. About: shape, colour and materials, animation and effects, screen and UI. No words.
- **The scores side by side:** the whole screen, the owner 4, the overseer 6, the verifier 6; the marks alone, the owner 12, the overseer 9. The owner is 2 below the overseer on the whole screen (D22 asks for a stricter re-score from 3). R4's pictures were taken before the shadows merged.

**What changes in the plan after the owner's verdict on review R4** (plan, section 12, D30): the areas are read as asks for the marks (ask A6): soft edges, the game's painted palette, zones that ease in and out, a smooth meter and a real-time state swell, marks legible at the play camera. 3D3-SM1-orders carries them; the lead has request OV-R13.

Also started in the night: 3D1-WM1-buildings at 00:23Z (the vault bigger and at 20 of 20; asks A1 and A2 are now "being built") and 3D1-KT1-props, by D25; 3D1-LL1-light on LL1's seat. 3D3-DT1-cover merged with the shadows (data only, no picture).

### 1 December 2026: the day's report (18:50Z)

**In one line:** two things changed in the heist today: the vault is a sculpted, painted model, and the panels are slimmer so more of the island shows. The ground, the other buildings, the trees and the light look as they did at day 0. The whole heist screen scores 4 of 20 (day 0: 3).

**Merged today** (with the gain its blind comparison rated):

- 3D1-WM1-hero-piece (cec2fbe6, 10:59Z): clear at the play camera, large at the close zoom. Review R1.
- 3D1-SC1-screen (ecdaf351, 15:50Z): clear on the heist screen, slight to clear at home. Review R2.
- 3D1-M1-audit-set (8271d911, 08:51Z): the tool that renders the audit pictures and stores day 0. It changes no picture.
- 3D3-DT1-sight (a2aff30a, 18:18Z), phase 3: the simulation now hands the screen each guard's sight zones, cover and hearing (the frozen data spec). Data only: no picture changes until the stealth tasks draw it, so it has no review.

**Pictures,** rendered from main at 40af4c16 with `tools/render/audit.py`, day 0 beside today:

| Picture | Day 0 | Today |
|---|---|---|
| The heist at the play camera | ![day 0](audit/2026-12-01/heist_play_day0.jpg) | ![today](audit/2026-12-01/heist_play.jpg) |
| The heist at the close zoom | ![day 0](audit/2026-12-01/heist_close_day0.jpg) | ![today](audit/2026-12-01/heist_close.jpg) |
| The realm at home | ![day 0](audit/2026-12-01/realm_home_day0.jpg) | ![today](audit/2026-12-01/realm_home.jpg) |

- **The heist at the play camera:** the panels take less of the screen (the clear world rose from 39% to 56%), and the vault is a made object with tiles, a lid and gold trim. At this size the vault is still small, and the rest of the island is unchanged.
- **The close zoom:** the vault's gain is large here; nothing else moved.
- **The realm at home:** the island is now whole, but drawn smaller, with empty sky below (review R2's weak point).

**Hours:** 33 hours of estimates merged today: 26 of them changed a picture (the hero piece 16, the clear screen 10), 7 are the sight data of phase 3, besides the audit tool. Since day 0 (this morning): the same 33, 79% of them picture-changing.

**Numbers:** the heist frame holds at 120 draw calls and 91,889 triangles; no building throws a sun shadow yet (0 triangles in shadows at heist_play).

**Not done, or went wrong:** the shadow pass (3D1-LL1-shadows) went back three times (10:55Z, 12:35Z, 17:36Z). The last send-back: emberreach at dusk is worse than main, the heist's dusk shadows are near-black and hard, and home is not yet reliably better. Five tasks wait on it. The overseer let the loop run, since its line is near the bar (15 of 20); a fourth send-back would make it consider splitting the task.

**Next:** the shadow pass, then the light task, then the sculpted buildings with the vault at its new size. Tomorrow's pictures should show the shadows, if they pass review.

**The owner's verdicts today:** R1 (the vault) and R2 (the clear screen), both "Better, but not enough", recorded under their reviews below. From R3 on, each review also asks for the owner's score (D22).

**In one line:** no picture changed today. The owner judged the current look, and the plan was revised to aim far higher.

**The pictures, as the game looks now.** These are the stills the plan already holds. The audit set's own day-0 pictures are rendered by the first task of phase 1 and added to this entry then.

The heist, at the camera the owner chose:

![The heist today, at twice the phone's size](style-frames/today-2x.jpg)

The heist's play area, and the same in grayscale:

![The heist's play area, and the same in grayscale](stills/heist-play-band.jpg)

The realm at home, ours beside the design's:

![Our realm screen beside the design's](stills/realm-vs-design.jpg)

The universe map, ours beside the design's:

![Our universe map beside the design's](stills/universe-vs-design.jpg)

The character screen, ours beside the design's:

![Our character screen beside the design's](stills/character-vs-design.jpg)

**What they show** (plan, section 2):

- The ground is a flat green disc with decoration scattered evenly.
- Nothing casts a shadow.
- The realm is sparse: a few plain buildings on a lawn.
- The figures are the smallest and faintest things on the heist screen.
- Large panels cover the top quarter and the bottom third.

**Merged today:** nothing that changes a picture.

**Hours:** phase 0's eleven tasks, 58.5 hours of estimates. None of them changed a picture; they built the measuring tools, the baseline and the style frames.

**Numbers at day 0** ([`baseline.md`](baseline.md), the heist row):

| Measure | Day 0 |
|---|---|
| Buildings with a shadow on the ground | 0 of 1 |
| Triangles drawn into the sun's shadow map | 0 |
| Figure pixels near the ground's gray, worst figure | 32% |
| Crew and guard height | 24.2 and 38.9 points |
| Clear world band | 39% |
| Mesh triangles; draw calls | 56,480; 120 |
| Find-it test, right answers | 7 of 50 |

**The owner's verdict (1 December 2026), in the chat of the overseer session:**

- On the style frames: "Today, but we need to do way way better than this in terms of quailty for the 3D".
- On the plan: "I turned on Fable 5.2 to improve the plan so we make 100% sure this is way better in terms of 3D art, world characters and everything. We cannot have this amount of hours just barely improving each thing."
- On the revised plan: "The plan is not about matching the design quality is about doing way better. Closer to clash of clans level in the 3D part".
- On the open decisions: "Then you need to be the one deciding."
- With five pictures of Clash of Clans: "Here are the images to help".
- On the plan's gaps: "Are there any gaps in the plan, if there are fix them and then make sure the plan reaches the agents when needed".

**What changes in the plan** (done the same day; plan, "What changed in this revision"):

- The camera stays at 15 tiles and the figures at true size. The closer-camera work is removed.
- Thirteen finish targets (F1 to F13) are added beside the reading targets.
- Phase 1 becomes one realm brought to the full bar, shown to the owner before the work spreads.
- An art task merges only when a blind before-and-after comparison rates its gain "clear" or "large".
- About 50 large tasks replace about 210 small ones; at least 80% of each phase's hours must change a picture.
- The shadows, the renderer, glow, the budgets and sculpted buildings become questions the owner decides on a picture or a phone (D4, D12 to D14).

**What changes in the plan after the owner's third answer** (done the same day; plan, "Second revision"):

- The bar is Clash of Clans level of finish, in Ruleborn's own world. The design's stills are no longer the bar. Nothing of Clash of Clans is copied.
- Buildings and props are sculpted, painted and lit in advance, as the characters are. They are no longer assembled from plain shapes in flat colour (D14).
- A hero piece comes first: the vault and the ground round it, taken as far as this route can go, in about 16 hours. The overseer shows it to the owner as soon as it is done. If it falls short of the bar, the owner picks another route (D18).
- Each art task's picture is rated against the bar: far below, below, near, or at. The rating is shown in each day's report.
- The owner may send their own pictures of the bar (D17), and picks toon shading or soft painted shading on one picture (D16).
- The hours rise from about 470 to about 680, about 620 of them still to do; about 770 to 970 if they overrun as the interface programme did.

**What changes in the plan after the owner's fourth and fifth messages** (done the same day; plan, "Third adjustment"):

- The overseer decides the open decisions, and writes each in the plan's section 12. The owner's verdict overrules any of them.
- Decided: today's renderer stays, and shadows are drawn if the sun's shadow map does not show (D4). No full-screen glow; glow is drawn with light cards and bright paint (D12). The budgets hold, with a starting budget per model (D13). Buildings, props and ground are shaded softly with no ink outline, as the owner's pictures show (D16).
- The overseer scores the hero piece and the slice with a scoring sheet and decides the route and the slice's exit (D15, D18). It shows the owner the same day.
- Only the owner decides: the phone trial, any spending of money, lowering the bar, and the daily verdict.
- The owner's five pictures are described in [`reference/README.md`](reference/README.md), with a scoring sheet of ten lines. The pictures are not committed, because the repository is public. Day 0 scores 3 of 20 on the sheet: far below.
- The hero piece has a brief ([`hero-piece.md`](hero-piece.md)), and the slice's eleven tasks are written as cards ([`phase1-tasks.md`](phase1-tasks.md)). The lead had seeded the tasks a few minutes earlier, from the second revision; it brings them in line with the cards at its next cycle.

**What changes in the plan after the owner's question on gaps** (done the same day; plan, "Fourth adjustment"):

- Eleven gaps are closed. The plan's "Fourth adjustment" lists each with its fix.
- The slice's exit asks only for what the slice shows. The framing of the island at home, pile-ups by the vault, and the simpler far figures each have a task.
- The clear-screen task starts at once, on the fourth seat. Shadows and light are reviewed and merged before anything else, since six tasks wait on them.
- Each file has one holder. One check command is named everywhere.
- The lead writes every verifier's result in [`audit/verdicts.md`](audit/verdicts.md), and tells the overseer of the hero piece's hand-off in `docs/progress/requests.md`. The overseer reads both every two hours.
- Request OV-R2 tells the lead what to change at its next cycle, and to tell the three running builders. The overseer's session cannot message them itself.

**Next:** the audit set's day-0 pictures; the hero piece (task H); shadows that show, and colour, form and light (the slice's tasks 2 and 3). The hero piece shows whether the bar can be reached. Tasks 2 and 3 are the first pictures of the whole scene that should look clearly different.

**Review R1, the hero piece, 1 December 2026, 12:20Z** (shown to the owner in the chat the same hour):

- The vault is now a sculpted, painted model. It merged at cec2fbe6. Pictures: `audit/hero/round4/before_play.jpg` against `play.jpg`, and `before_close.jpg` against `close.jpg`.
- The verifier chose the after picture in 4 of 4 blind pairs: "clear" at the play camera, "large" at the close zoom. It scored 13 of 14 on lines 1 to 7.
- The overseer scored 12 of 14 (about 17 of 20): near the bar. Weak: the dome's lit and shade sides are almost the same value, and its tiles blur at play size.
- Decision (D18): the route spreads to the slice's other buildings and props, with four conditions (plan, section 6). No money route is needed.
- What it is not: the scene as a whole still looks as before. One small building changed.
- **The owner's verdict** (saved on the verdict page at 13:07Z): **Better, but not enough.** "The objective needs to be bigger. Since the vault is the objective it seems too small".
- At the owner's request ("Clear my selection now in the audit"), the overseer cleared that saved choice at about 14:00Z, so the owner can make the day's verdict once on the improved page. The words above stay as the record.
- **The owner's first verdict on the improved page** (13:21Z): **Better, but not enough.** "The vault is too small, hierarchically meaning that it is the objective, it should be bigger. Also it can look better like a 20/20 in your evaluation". The page keeps this version in its history; later edits are copied here as they come.

**What changes in the plan after the owner's verdict on the hero piece** (done the same day; plan, section 12, D20):

- The vault, the heist's objective, becomes the largest building in the realm: about 1.6 times its height and width at the play camera, taller and wider than any other building, and the first thing the eye finds on the heist screen.
- Its base stays on its own tile, so the crew's lanes stay open; the extra size is in its upper part (dome, crown, gold). Heads and markers by the vault stay at least 80% visible (Q4).
- The vault aims at 20 of 20 on the scoring sheet (the owner's verdict of 13:21Z): every line it is rated on (lines 1 to 7) at 2, at the play camera and at the close zoom, scored blind by the verifier. Today it stands at 12 to 13 of 14; the weak line is line 2, three tones (the dome's lit and shade sides too close in value), with its tiles blurring at play size (line 5 at play size). A vault under 20 of 20 goes back to WM1; it does not merge.
- 3D1-WM1-buildings does it, beside the other conditions on the vault. The lead passes the change to WM1 (requests OV-R3 and OV-R4 in `docs/progress/requests.md`).

**Review R2, the clear heist screen, 1 December 2026, 16:06Z** (asked in the chat at the overseer's check-in; the first review asked under the owner's order of one review per component):

- 3D1-SC1-screen merged at ecdaf351 (15:50Z). A layout change, not new art: the heist screen's panels are slimmer, so more of the island shows. Models, ground and light are as before. Pictures: `audit/screen/before_heist_sneak.jpg` against `after_heist_sneak.jpg`, the same at alarm, and `before_realm_home.jpg` against `round3_realm_home.jpg`.
- The verifier chose the after picture in 5 of 6 blind pairs, none worse: clear on the heist screen at sneak, vault and alarm; slight to clear at home. The clear world on the heist screen rose from 39% to 56% of the screen; draw calls stayed at 120. Line 9 (density): 1 of 2, below the bar (density is the slice's buildings, props and ground, still to come).
- What it is not: the home realm's island is now whole, but smaller than before, with empty sky below the falls, so its buildings read less well. On the heist screen the left column and the crew's portraits still sit over the island's lower-left edge.
- The overseer's decision: kept, since the heist screen is the screen the owner plays on and it is clearly clearer. The smaller home island is a step back, put right in phase 4 (realm screens) unless the owner says now.
- **The owner's verdict** (saved on the page at 16:09:55Z): **Better, but not enough.** About: size and hierarchy, shape, colour and materials, detail, ground, screen and UI. "I think it was improved, now the screen is not with too much information, but we can do way way better. Still not even close to a 12/20 for me"

**What changes in the plan after the owner's verdict on review R2** (done the same day; plan, section 12, D21):

- The owner judges the whole screen. The overseer scored the whole heist picture at the play camera on all ten lines: 4 of 20, far below (day 0: 3; the vault and the clearer screen moved it, nothing else has changed yet). Every review now shows this number beside the task's own lines.
- The slice's exit is raised: the whole heist picture must score at least 16 of 20 with no line at 0, scored blind by the verifier, besides every layer being near or at the bar. Under that, the lead sends the layers of the lines that fall short back to their tasks.
- The owner's areas are the sheet's lines 1, 2, 4, 5, 7 and 8 (outline, three tones, materials, detail, form, ground), carried by the shadow and light, ground, buildings and props tasks. The screen's leftovers stay in phase 4.
- The card of 3D1-M1-slice carries the new exit; the lead has request OV-R5 (ask A3 in `owner-feedback.md`).

