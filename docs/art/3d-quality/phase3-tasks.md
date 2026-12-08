# Phase 3: the task cards

The six tasks of phase 3, "Stealth and orders" ([`plan.md`](plan.md), section 6). The overseer wrote these cards on 1 December 2026, under `CLAUDE.md` order 9, when 3D1-SC1-screen was handed off.

**What phase 3 is for.** The player must be able to read three things on the heist: what a guard sees, how close the crew are to being seen, and what an order will do. Today the heist shows one cone and a state name. Phase 3 does not change how the world looks; phase 1 and phase 2 do that.

**Exit:** Q7 and Q8 pass; the find-it test reaches 90% (Q9).

## When these tasks may start

- **Not before 3D1-SC1-screen has merged.** Both touch the heist's markers.
- **Only on a seat no phase 1 art task is waiting for.** A phase 3 task never takes a seat from the slice.
- **The lead seeds these tasks from this page** and does not change a done-when without asking the overseer in `docs/progress/requests.md`.

## Rules for every phase 3 task

1. **Read first:** [`data-spec.md`](data-spec.md), whole; `plan.md` sections 4.2 (Q1, Q4, Q6, Q7, Q8, Q9) and 9; then this card. The marker tasks also read [`reference/README.md`](reference/README.md), line 9 of the scoring sheet.
2. **The data spec is frozen.** Its section 9 holds: additive only, no change to the stored replay, moves and not new rules. A need the spec does not list is a request to the overseer in `requests.md`, before any code.
3. **The simulation's results do not change.** The golden replay tests in `sim/` and the extension's byte-for-byte test pass unchanged on every task.
4. **The slice's gains are kept.** After each marker task Q1 (clear band at least 55%), Q4 (every head and marker at least 80% visible) and Q6 (one marker per actor, one per objective) still pass, measured with the audit set.
5. **Before and after pictures** of each marker task go in `docs/art/3d-quality/audit/<task>/`, rendered with the audit set. The verifier runs the blind comparison of the plan's section 8 on them, and the task merges only on "clear" or "large".
6. **The Superpowers skills** of `CLAUDE.md` order 8, and the verifier of order 7.

## The tasks

| Task | Seat | Model and effort | Hours | Deps |
|---|---|---|---|---|
| 3D3-DT1-sight | DT1 (data) | Opus 5.5, high | 7 | none |
| 3D3-DT1-orders | DT1 (data) | Opus 5.5, high | 8 | 3D3-DT1-sight |
| 3D3-DT1-cover | DT1 (data) | Opus 5.5, high | 2 | 3D3-DT1-orders |
| 3D3-SM1-stealth | SM1 (stealth markers) | Opus 5.5, medium | 11 | 3D3-DT1-sight, 3D3-DT1-cover; 3D1-SC1-screen merged |
| 3D3-SM1-orders | SM1 (stealth markers) | Opus 5.5, medium | 10 | 3D3-DT1-orders, 3D3-SM1-stealth |
| 3D3-SM1-finish | SM1 (stealth markers) | Opus 5.5, medium | 3 | 3D3-SM1-orders merged without D30's bullet (else not opened) |
| 3D3-M1-findit | M1 (measure) | Sonnet 5.5, medium | 4 | 3D3-SM1-orders; 3D1-M1-slice merged |

The data tasks change `sim/` and `client/ext/`, so they run at effort high (order 7). The three data tasks run one after the other on one seat, because they all move code in `sim/src/lib.rs`. 3D3-DT1-cover was added on 1 December 2026 (plan section 12, D23), when 3D3-DT1-sight's rewording of the cover table left the bush rule to the screen.

### 3D3-DT1-sight

**Files.** `sim/src/lib.rs`, `sim/src/guard.rs`, `client/ext/src/lib.rs`, their tests. No GDScript.

**Done when:** `zones(index)`, `cover()` and the `heard` key of `guards()` exist as [`data-spec.md`](data-spec.md) sections 5 and 6 describe them; the zone tests are one private helper that `noticed()` and `sight_zones` both call; a sim test shows that the tiles with a zone and bit 2 clear equal `seen_tiles`; the golden replay tests pass unchanged; the extension's byte-for-byte test also reads `zones()` and `cover()` every tick and still passes; `zones()` is timed on the pilot realm's largest island in the client's build, and the figure is added to the spec's section 8; `bash tools/run_checks.sh` passes.

### 3D3-DT1-orders

**Files.** As 3D3-DT1-sight.

**Done when:** `noise(x, y, gait)`, `route(actor, x, y)` and `foresee(actor, x, y, ticks)` exist as the spec's sections 6 and 7 describe them; `phase_noise` calls `sound_reach` and `MoveTo` calls `route_for`, so a preview and the real thing cannot differ; a preview never spends a wall pass (a test); `foresee` never touches the heist's own world, its command log or its replay (a test that compares the replay's bytes before and after 1,000 calls); a test shows `foresee`'s `seen_tick` and `arrives` equal what then happens when the order is given; `foresee` at its cap of 300 ticks is timed on the pilot realm's largest island in the client's build, and the figure is added to section 8; if it is over 4 ms there, the builder says so in `requests.md` and lowers nothing on its own; the golden replay tests pass unchanged; `bash tools/run_checks.sh` passes.

### 3D3-DT1-cover

**Files.** As 3D3-DT1-sight.

**Done when:** `cover()` sets bit 4, "hides now", as [`data-spec.md`](data-spec.md) section 5 describes it: the cover check `noticed()` makes, the bush's crew count included, is moved into one pub helper that `noticed()` and `cover_tiles` both call (a move, not a new rule); a sim test shows that, on every tick of a heist with crew in tall grass and in bushes (one and two crew members in a bush), the tiles with bit 4 set are exactly the tiles where `noticed()` treats a still crew member as hidden; bits 0 to 3 are unchanged (a test); the golden replay tests and the extension's byte-for-byte test pass unchanged; `bash tools/run_checks.sh` passes.

### 3D3-SM1-stealth

**Files.** New files of its own beside `fx_ground.gd` in `client/world/`, named in its status file, and the calls that hook them into `world_view.gd` and `overlay_hud.gd`. It does not edit `fx_*.gd` or `law_fx*.gd`, which 3D1-LL1-life holds; it asks LL1 through the lead for any change there.

**Done when (Q7):**

- **Three zones.** The chosen guard, or the nearest when none is chosen, shows its near, mid and far zone on the ground from `zones()`, told apart by tone and not by colour alone. The corner of the eye is drawn fainter. Other guards keep a thin cone.
- **Hiding places.** Unlit tiles, and the tiles that hide a crew member now (`cover()` bit 4, D23), are marked inside a shown zone, and only there, so the ground stays quiet (Q5). The screen never counts the crew in a bush itself.
- **The meter.** Each guard's suspicion shows as one meter on its own marker, filling toward the next state's threshold (200, 600, 1000, the spec's section 3). It is part of the guard's one marker (Q6), not a second one.
- **Six states.** Each of the six states has its own icon, told apart in gray and at play size. A change of state is seen within half a second. The screen reads the state and never computes it.
- **Heard.** A guard that heard a sound shows where it came from, from `heard`.
- **Proof.** One picture per state; one picture of the three zones on flat ground and one across a height change; a 10-second clip of a guard rising from Unaware to Alerted and falling back. Rules 4 and 5.
- Text at 200% and high contrast still pass. No frozen contract changes.

### 3D3-SM1-orders

**Files.** As 3D3-SM1-stealth.

**Done when (Q8):**

- **The path.** While the player aims an order, the path from `route()` is drawn before it is confirmed. No path, or a path across a wall, is shown as such.
- **Where the crew will be seen.** The point from `foresee()` is marked on the path, with the guard that sees it. A path with no such point reads as safe at a glance.
- **How loud.** The reach of the order's noise from `noise()` is drawn on the ground for the chosen gait, and a guard inside it is marked.
- **Cost.** `foresee()` is called when the target tile changes, not every frame. The heist holds its frame budget of §21.3 while the player drags a target, measured on the pilot realm's largest island.
- **The preview is honest.** A test gives the order after a preview and shows the crew is seen where the mark said, or not seen when it said safe.
- **One finish for every mark on the ground** (D27, the overseer's look at 3D3-SM1-stealth). The path, the seen point and the noise reach are painted marks with soft edges that follow the ground, and the stealth zones are brought to the same finish: no hard square tile outlines. The hide ring is told apart from the heard ripples, and the open and closed eye icons are told apart in gray at play size.
- **Colour, motion and size** (D30, the owner's verdict on review R4: shape, colour, motion, screen). The marks use the game's painted palette, not a flat red wash; the zones ease in and out when a guard is chosen; the meter fills smoothly and a state change swells in real time; every mark stays legible at the play camera, not only close up.
- **Proof.** Three pictures (a safe order, a seen order, a loud order), one picture of the stealth zones before and after their new edges, a real-time clip of a guard rising from Unaware to Alerted, and one clip of a dragged target. Rules 4 and 5.

### 3D3-SM1-finish

**Opened only if** 3D3-SM1-orders merges before its card carried D30's "colour, motion and size" (it was under review when the owner's verdict on review R4 came in). Otherwise this task is closed unopened.

**Open, 7 December 2026** (plan D32): 3D3-SM1-orders merged first, so this task opens, with the video audit's three world items added ([`audit/video-audit-2026-12-03.md`](audit/video-audit-2026-12-03.md); the plan's fifth adjustment).

**Files.** As 3D3-SM1-stealth, plus the world-event files the three audit items need. One holder per file (plan section 7): the lead checks that no running task holds them before it starts this one, and names them in the launch prompt.

**Done when:**
- the bullets "one finish for every mark on the ground" (D27) and "colour, motion and size" (D30) of 3D3-SM1-orders hold for every mark the two stealth tasks draw, with the pictures and the real-time clip that card names;
- **the alarm has a visible cause** (audit L-D4-S31-05): each alarm step plays a ping in the world at its source (the guard who saw, the ward that rang), readable at today's camera in a real-time clip, and the alarm panel pulses with the step;
- **a capture is seen** (audit D7-S31-08): a caught member is shown being caught at its spot, with a short burst and a callout there; it does not just vanish, and the camera does not jump;
- **marks stay in the playfield** (audit D4-S23-02): no world mark draws over the HUD's panels, in the heist or the replay, shown in a picture of each;
- heist_play, the main picture, shows an aimed order and an alarm step, and its blind before-and-after reads "clear" or "large" (plan D32);
- Q1, Q4 and Q6 still pass; rules 4 and 5.

### 3D3-SM1-polish

**Opened by D36** (the owner's verdict on review R5, 8 December 2026: "Better, but not enough", the marks alone 15 of 20, areas light and shadow, animation and effects, screen and UI; ask A7). Takes the next free seat; Opus 5.5 at effort medium (a look task in one track's files, order 7).

**Files.** As 3D3-SM1-finish (`client/world/stealth_*.gd`, its tests and its audit folder); any other file only by the lead's grant, named in the launch prompt.

**Done when:**
- the full-screen red frame at an alarm step is gone; the step shows as a glow at the alarm panel and a ping at the cause's spot, in the game's palette;
- the capture's burst and callout, and the alarm step's ping, read at the play camera in heist_play (not only close up), and move smoothly in a real-time clip;
- a "found" step is placed where the guard found the body, not at the knocked-out guard's tile;
- the blind before-and-after on heist_play reads "clear" or "large", no picture worse (plan section 8); Q1, Q4 and Q6 still pass; rules 4 and 5.

### 3D3-M1-findit

**Files.** [`find-it.md`](find-it.md), the audit set's code, `docs/art/3d-quality/audit/findit/`.

**Done when:** the find-it test of [`find-it.md`](find-it.md) is run again on main, with the same 50 questions and the same scoring against the mask, plus the stealth and order questions the builder adds and lists (which zone is this tile in, will this order be seen, which guard is closest to alerted); the result is written in `find-it.md` beside the 14% of phase 0; each wrong answer is listed with its picture; the builder changes no game code. **The task is done when the test is run and reported honestly, whatever the score.** If the score is under 90%, the lead tells the overseer in `requests.md`, and the overseer decides what follows.

## Order

- 3D3-DT1-sight may start as soon as a seat is free under "When these tasks may start". It needs nothing from the slice.
- 3D3-SM1-stealth starts once 3D3-DT1-sight and 3D1-SC1-screen have merged.
- 3D3-M1-findit runs last, after the slice has merged, so that it measures the new world and the new markers together.
- The lead tells the overseer in `requests.md` when 3D3-SM1-stealth is handed off. The overseer looks at its pictures before 3D3-SM1-orders builds on it.
