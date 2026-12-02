# DT1 data track: progress

- Status: Ready: 3D3-DT1-cover (branch `claude/3d-sight`, ready_sha
  `3bdd8f13`, pre-check PASS at 00:08Z on main `cd6b6698` merged in;
  `owners.py diff` clean). Waiting for the lead's verifier.
- Progress: 3 phase 3 data tasks (3D3-DT1-sight merged in cycle 237,
  3D3-DT1-orders merged in cycle 240, 3D3-DT1-cover ready).
- Done: `World::hides_still`, the tall grass and bush check moved out of
  `noticed()`; `cover_tiles` bit 4 from it; the sim test over every tick;
  the extension's heist test sees bit 4; the spec (additive); the
  review's five fixes.
- Next: the lead's review and merge.
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| Sim: `hides_still` moved out of `noticed()`; `cover_tiles` bit 4 | 1.5 | done | `0303085f`; goldens unchanged |
| Sim test: bit 4 equals `noticed()` hiding a still crew member, every tick (grass, lit grass, lone, shared, empty and lit bush); bits 0 to 3 unchanged | 1.5 | done | `0303085f`; 370 sim tests pass |
| Extension: `cover()` doc and heist test (bits 0 to 4, bit 4 seen) | 0.5 | done | `0303085f`; 14 ext tests pass, golden 697 bytes unchanged |
| Spec section 6 bit 4 source and note; section 9 moves list | 0.5 | done | `0303085f`; additive |

## Handoff

- 3D3-DT1-cover claimed 2026-12-01T23:25Z on `claude/3d-sight` (main
  `85a38216`, 3D3-DT1-orders included); main `cd6b6698` merged at
  `3560f41a` (docs only, clean).
- **The move** (`sim/src/lib.rs`). `World::hides_still(tile, guard_here)`
  is pub: false when the tile is lantern-lit; tall grass hides unless the
  guard stands on the tile; a bush hides while at most one active crew
  member stands in it; any other tile, false. `noticed()` calls it, for a
  still crew member, with `guard_here = from == to`, then checks the hide
  beyond as before. A move, not a new rule:
  - `noticed()` is pure and every hide returns `None`, so their order
    does not change an answer.
  - The old bush rule counted active crew whose `seen_at` was the tile
    and asked for exactly one. A still crew member is active, stands on
    its own tile and its `seen_at` is its tile (Mirage moves only the
    walking), so the count includes itself: "at most one" is "exactly
    one" there, and the count by `at` is the count by `seen_at`.
  - A bush has no hide beyond, so moving the bush out of the old match
    leaves the hide beyond's arm as it was.
- **Bit 4** = `hides_still(tile, false)` in `cover_tiles`: the tile's
  answer for a guard on another tile. An empty bush reads set (the first
  crew member to step in is hidden), two in it read clear. A hide beyond
  stays bit 3 alone, since it depends on the guard's distance. The
  stillness law, a tunnel and Mirage are not in the bit (they are about
  the crew member, not the tile). The spec says this under section 6's
  table (additive) and lists the move in section 9.
- **The sim test** (`hides_now_is_where_noticed_hides_a_still_crew_member`)
  runs a three-member heist on the example island with bushes at (0, 8),
  (2, 8) and (5, 8), tall grass at (1, 7) and (3, 8) and a lantern at
  (6, 6); the crew go one, then two, into the (2, 8) bush, split, and
  regroup. On every tick, for each awake guard and each grass or bush
  tile in its sight (not its own tile), it stands a still crew member
  there (the one there, or the first active one moved in) and checks
  `noticed()` hides it exactly when bit 4 is set. It requires each of the
  six cases (grass, lit grass, a lone bush, a shared bush, an empty bush,
  a lit bush) at least once. Bare ground never has bit 4. It failed
  before the bit was set (tick 0, guard 1, tile 88, tall grass).
- **Bits 0 to 3 unchanged:** the cover test now checks `c & 15` against
  the private functions and that bits 5 to 7 are clear.
- **The extension** (`client/ext/src/lib.rs`): the `cover()` doc names
  bit 4; the heist test checks bits 5 to 7 clear and counts ticks with
  bit 4 set. The byte-for-byte test is unchanged (697 bytes).
- **`sim/systems.json`** gains the new test's name under "Line of sight"
  (the launch prompt's exception).
- **At merge:** `python3 sim/status.py` on main records the new test, as
  in cycles 237 and 240.
- **Review** (Superpowers `requesting-code-review`, a fresh subagent on
  `0303085f`): ready, nothing critical or important; the refactor is
  equivalent for every input, the spec edit additive, the extension test
  stricter. Its five minors, all fixed at `3bdd8f13`:
  - The cover section is data-spec section 5 (section 6 is noise); the
    card says "section 6", and the code had followed it. Now section 5
    everywhere (DT1-R4).
  - `cover_tiles`' doc comment names bit 4.
  - The sim test checked only that `cover` and `noticed` agree (both go
    through `hides_still`); it now also asserts each case's own answer
    (grass, a lone bush, an empty bush hide; lit grass, a shared bush, a
    lit bush do not). Two mutants that passed before now fail it: a bush
    hiding up to two, and no lantern check.
  - Bit 4 is asserted only on tall grass or a bush and never lit, so a
    thicket, a canopy or steam setting it would fail.
  - The spec's bit 4 note: a guard who walks onto the grass tile is not in
    the bit, and on a bush with one crew member in it the bit is about
    that crew member.

## 3D3-DT1-orders history (merged in cycle 240 at `d9a0f5a9`, ready_sha `19ffb196`)

- 3D3-DT1-orders claimed 2026-12-01T18:25Z on `claude/3d-sight`, from main
  `d52ec289` (3D3-DT1-sight's work included).
- **The sim moves** (`sim/src/lib.rs`), moved out unchanged:
  - `World::silent(gait)`: Wild hunt's skip of a running footstep.
    `phase_noise` checks it first and `continue`s, as before.
  - `World::sound_reach(tile, sound)`: steps 2 to 5 of the spec's
    section 6 (surface, `NoiseRadius`, the alarm's extra, the chords).
    `phase_noise` calls it.
  - `World::route_for(ri, to) -> (route, crossed_wall)`: the route choice
    of `MoveTo` (tunnel mouth, `find_over_wall` with a wall pass,
    `find_through`). It takes `&self`; `MoveTo` calls it and then spends
    the pass itself (`wall_pass &= !used`).
  - `Gait::from_command` is pub, for `noise()`'s gait argument.
- **The extension** (`client/ext/src/lib.rs`): plain-type helpers
  `noise_view`, `route_tiles` and `foreseen`, and the `#[func]`s `noise`,
  `route` and `foresee` over them. Coordinates are whole tiles. `foresee`
  clones `w()`, gives the `MoveTo` at the tile's centre on the copy, and
  reads it before the first step and after each, up to 300 ticks or the
  clock, stopping once all three answers are known.
- **The tests.** Sim (`sim/src/tests.rs`): `sound_reach` and `silent`
  foretell what the guards then hear; `route_for` spends no wall pass;
  `route_for` is the route every `MoveTo` takes. Extension
  (`client/ext/src/tests.rs`): 1,000 `foresee` calls leave the replay's
  bytes, checksum, log and tick unchanged, and the heist then plays out
  byte for byte as one never asked; `foresee` equals what the replay's own
  `give` and `step` then do, over 45 orders (several seen, arrived and
  heard); `route()` equals the route the order sets; no preview spends a
  wall pass; `noise()` equals the noise phase's field on every tile and
  gait, and Wild hunt silences a run. A mutation (reading the copy one
  tick late) fails the foresight test.
- **The spec.** Section 7 spells out how `foresee()` is read (additive):
  tiles, k from 0, guards in index order, `heard()` naming the nearest
  sound, -1 for what is not there, the current realm only. Section 8 holds
  the timing.
- **Timing** (release profile, as the client builds; 1,680 calls an
  island level at the 300-tick cap, best of 3): level 5 (196 tiles)
  0.75 ms mean, 1.17 ms worst; level 3 (144 tiles) 0.81 ms mean, 2.47 ms
  worst. Under the card's 4 ms, so no request in `requests.md`.
- **`sim/systems.json`** gains the three sim tests' names (DT1-R3).
- **At merge:** `sim/status.json` predates the three new sim tests;
  `python3 sim/status.py` on main records them, as cycle 237 did for the
  sight tests (outside this task's files, so not committed here).
- **Review** (a fresh reviewer, d52ec289..3f8f3dd8): no critical or
  important finding; ready. Of its eight minors, fixed:
  - `phase_noise`'s doc comment had ended up on `silent`: moved back.
  - `foresee` now refuses what the replay's own `give` refuses (before
    the landing across a universe; no room left in the replay), through
    a plain `foresight` method; a test that fails without each guard.
  - The sim test gains the downed crew member it named.
  - The foresight test also checks that the guard named really sees on
    the next tick (`Guard::saw`), not only the same reading.
  - Spec: `route()` inside a tunnel, the masking of `heard_tick` by a crew
    member on the same tile, `load`ed replays, the universe limit stated
    as a limit on "exact", and section 7 citing the worst time (2.47 ms).
  - Not taken: committing the benchmark (section 8's earlier timings are
    uncommitted too); the compile-time wall-pass tests stay as guards.

## 3D3-DT1-sight history (merged in cycle 237, ready_sha `015fac3c`)

- **Last verified commit: `015fac3c`** (pre-check green, the ready_sha).
  Later commits change only `docs/progress/`. `owners.py diff` names one
  path outside the task's files, `sim/systems.json` (DT1-R2). Main has
  moved since (cycles 235 and 236, docs and the audit page only); not
  merged here, so the ready_sha stays the checked tree.
- 3D3-DT1-sight claimed 2026-12-01T15:55Z, branch `claude/3d-sight` from
  main `c40b39ce`; main merged at `76819c96` (clean).
- **One helper.** `World::sight_zone(gi, at)` (private, `sim/src/lib.rs`)
  holds the cone, the sight floor, the line of sight and the zone pick.
  `noticed()` calls it and then applies the hides (grass, the hide beyond,
  the bush); `sight_zones(gi)` calls it on every tile centre. The checks
  are pure and keep their order, so `noticed()` gives the same answers,
  and the goldens pass unchanged.
- **The bytes.** `sight_zones`: the zone (1 near, 2 mid, 3 far) in bits 0
  and 1, bit 2 for the corner of the eye, 0 when the tile is not seen;
  empty for a bad index or a guard that is not awake. `cover_tiles`: bit 0
  unlit, bit 1 lit (an ember vent's burst included), bit 2 tall grass or
  bush (the feature alone; the bush's crew count is `noticed()`'s), bit 3
  a hide beyond. The spec's section 5 says both notes.
- **The tests** (`sim/src/tests.rs`) run over every tick of four heists:
  the planned one, the planned one with a lantern, a thicket, a bush and
  dark tiles placed around guard 0, the example island, and a generated
  level-5 island. Zoned tiles with bit 2 clear equal `seen_tiles`. A
  raider placed on any tile that does not hide it is noticed exactly when
  the tile has a zone, and the near zone fills faster than the mid. Every
  cover bit matches the private functions it comes from. A guard's
  `heard` is the sound's tile.
- **`sim/systems.json`.** `sim/status.py` fails on a test no system
  claims, so the four new tests are named there: three under "Line of
  sight", the heard test under "Noise". The file is outside the task's
  files; see DT1-R2.
- **The spec's section 5, bit 2 of `cover()`.** The table read "tall
  grass, a bush with one crew member"; the bit is the feature alone, so
  the row now says the bush hides while one crew member stands in it, and
  a note under the table says why. That spells out the existing source
  (`Grid::feature`) and adds no rule.
- **Review** (Superpowers `requesting-code-review`, a fresh subagent):
  ready, nothing critical or important. Fixed from its minor list: the
  heard test now runs each tick by hand up to the noise phase and checks
  the heard tile is a crew member's tile there, and that the full step
  agrees; the extension test checks that a bad index or a guard that is
  not awake gives no bytes, and an awake guard one per tile; the stale
  "checked last" comment in `noticed()`; the spec row above. Left as is:
  the cover test's expected bits use the same private functions as the
  code, because the spec defines the bits by them; `seen_tiles` keeps its
  own sight tests, held to `sight_zones` by the equality test.
- **Timing** (release profile, as the client builds): one `zones()` on the
  Heart's level-5 island (196 tiles) takes 15.8 µs on average and 30.1 µs
  at worst; `cover()` takes 1.0 µs. The GDScript boundary is not included.

## Phase 0 history (3D0-DT1-data-spec, merged)

- Last verified commit: `1657b290` (pre-check green, 2026-11-25T20:30Z;
  the ready_sha). Main's cycle 201 bookkeeping (only `docs/progress/`) is
  merged after it; the branch head differs from the ready_sha only there.
- **Resync, cycle 200.** Main merged at `76995042` (clean). The verifier's
  three findings, each read off `sim/src/lib.rs`:
  - Section 3's fill now lists ×3/5 at realm level 1 (`REALM_WATCH`,
    applied in `noticed` with `SuspicionFill`), says the product is rounded
    down once, and that the Glare's floor of 67 is not scaled by it. The
    worked example gives both cases: 117 a tick from realm level 2 up
    (Suspicious ticks 2 to 5), 70 a tick at level 1 (Suspicious on tick 3,
    Investigating on tick 9). The "never skips" claim holds at every level
    (3 × 70 = 210 at level 1).
  - Sections 2 and 5: the realm watch's sight factor (×3/4 at level 2,
    ×7/10 at level 3, in `sight_at`) is named among what scales the zones.
  - The Lantern Glare's reach: 4 m, 8 m from alarm level 4
    (`glare_reach`), which the alarm-widening laws leave alone.

- **Resync, cycle 197.** The verifier passed the extension work and failed
  section 3 of the spec (the guard states). Main merged at `b4e0075`
  (clean), and again at `6f1b5513`: the pre-check on `d9022669` failed
  `owners.py`'s self-test only because the branch's copy of the backlog
  still had 3D0-M1-budget-split live (`client/tests/shots/**`); it is
  merged on main. Full checks pass on `6f1b5513` (the ready_sha). The
  fixes, all from the source:
  - Section 3 is rebuilt from `phase_states`, `enter`, `lure` and `land`:
    the rank rule; a table of how each state is entered and left (Searching
    at alarm level 6; Returning after Investigating's search and after
    Searching's 600 ticks; Investigating by a spread and a lure; Alerted
    only by the meter); the three ways into Investigating that are not the
    meter; Delay; the meter's fill (summed over the crew, Scree ×5/4,
    Glare), fall, the 15-tick hold and the landing's 250 (Suspicious, not
    Investigating).
  - "A meter can skip Suspicious" is gone: at the base rates a tick adds
    at most 351, so the meter alone never crosses 200 and 600 at once.
  - Section 6: Wild hunt is a `continue` in `phase_noise`, not a reach of
    0 (`noise::field` with reach 0 still reaches the source tile).
  - Section 7: `route()` leaves out the start tile, as `path::Route` does;
    `route_for` takes `&self` and returns whether it crossed a wall, and
    `MoveTo` spends the wall pass itself.
  - The comment in `client/tests/shots/heist_suspicious.gd`: a near
    sighting passes through Suspicious, for a few ticks.
- **The status file at the ready_sha.** The pre-check runs on a commit,
  and its result is recorded in a later commit, so `DT1.json` at the
  ready_sha reads `working`. The branch head after it differs only in
  `docs/progress/` (protocol: the candidate may differ from the ready_sha
  only there); the head is the one to merge.
- **Earlier work, unchanged:** `81706999` (`guards()` and the replay test,
  golden 697 bytes, SHA-256 `afc82a08…d4e179a8`), `fdf380a0` (the shot:
  guard 0 Suspicious at tick 69, meter 204).
- **DT1-R1** stands with its default: the lead adds the shot's `.uid` at
  merge.

## Tried and failed

- **`Island::example_open` has no guards.** The test and the shot use
  `Island::example` and the island fixture.
- **A meter can skip Suspicious.** Hearing jumps straight to
  Investigating, and so do a landing within earshot and a rush into the
  near zone. A first target at (2, 8) gave Investigating with no
  Suspicious tick. The shot walks into the far zone instead, where the
  meter fills by 12 a tick.
- **Orders given at tick 0 do nothing.** The shot gives its moves after
  the first step.
- **Too short a heist is refused.** A recording shorter than
  `sim::MIN_TICKS` gives a `Length` refusal; the test records
  `MIN_TICKS`.

- **2026-11-25, cycle 197: the first section 3 was written from the
  states' names, not the code.** It had a landing put a guard in
  Investigating, a near rush skip Suspicious and a spread make a guard
  Alerted; the verifier found all three wrong. The entry above, "A meter
  can skip Suspicious", is wrong in the same way for the landing and the
  rush: the (2, 8) target's straight jump to Investigating was hearing.
  Section 3 is now read off `phase_states`, `enter`, `lure` and `land`.

## Requests

- **DT1-R4** (to the lead, not blocking): the card for 3D3-DT1-cover
  (`docs/art/3d-quality/phase3-tasks.md`) cites "data-spec section 6" for
  `cover()`'s bit 4; `cover()` is in section 5 (section 6 is noise). The
  work follows section 5 and the card's done-when is otherwise met.
  Default: the lead passes it to the overseer under "Overseer" in
  `requests.md`; nothing else changes.
- **DT1-R3** (to the lead, not blocking; granted in cycle 238): `sim/systems.json` gains the
  three new sim tests' names, which `sim/status.py` requires; it is
  outside 3D3-DT1-orders' files. Default: the lead adds
  `sim/systems.json` to the task's `exceptions` at merge, as for DT1-R2.
- **DT1-R2** (to the lead, not blocking): `sim/systems.json` gains the
  four new tests' names (four lines), which `sim/status.py` requires;
  it is outside 3D3-DT1-sight's files and no live task holds it. Default:
  the lead adds `sim/systems.json` to the task's `exceptions` at merge.
- **DT1-R1** (to the lead, not blocking): Godot writes
  `client/tests/shots/heist_suspicious.gd.uid` on the first run. It is
  outside DT1's files and left untracked; every other shot's `.uid` is
  tracked. Default: the lead adds it at merge.
