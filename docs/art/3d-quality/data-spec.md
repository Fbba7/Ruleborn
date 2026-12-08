# What the extension hands the 3D (the data spec)

The data track's phase 0 deliverable for the 3D quality plan
([`plan.md`](plan.md), phase 0, step 5, and section 9). It lists every
field the plan's screens need from the extension (`client/ext/src/lib.rs`,
the class `RulebornReplay`), with its type, where the simulation computes
it and what reading it costs.

This spec is **frozen at the end of phase 0.** Phase 1 builds against it.
How it may change after that is in "Freeze rules", at the end.

## Contents

1. Where the fields come from
2. Guards (phase 0: done)
3. The six states and the meter
4. What the screen already has
5. Phase 1 additions: sight on the ground
6. Phase 1 additions: noise
7. Phase 1 additions: order previews
8. Costs, measured
9. Freeze rules
10. Who reads what

## 1. Where the fields come from

Every field below is read from the simulated world (`sim::World`) by the
extension at the moment the client asks. Nothing is stored for the screen,
and nothing is written back into the world.

- **The world read.** Every function reads `w()`: the world of the realm
  the crew is in during a crossing, or the heist's own world otherwise.
- **Units.**
  - Positions and distances are in tiles. One tile is one metre.
    They are converted from the simulation's fixed point (`Fx`, 32
    fractional bits) by `tiles()`.
  - Angles are in radians, converted by `radians()`.
  - Tile indices are row-major, `y * width + x`, over `size()`.
- **The replay does not change.** The stored replay (`Heist::encode`,
  `sim/src/replay.rs`) holds the seed, the island digest, the rules
  version, the ticks, the crew, the commands, the era data and one checksum
  a second. It holds no guard and no tile state, so a field the screen reads
  cannot change it. The test
  `reading_the_guards_every_tick_leaves_the_replay_byte_for_byte`
  (`client/ext/src/lib.rs`) shows this for `guards()`:
  - it reads every guard every tick of a recorded heist;
  - it records the replay;
  - it compares the bytes with a golden pinned from main's code before this
    change: 697 bytes, SHA-256 `afc82a08…d4e179a8`.

## 2. Guards (phase 0: done)

`guards() -> Array[Dictionary]`: one dictionary per guard, in the world's
guard order. That order is stable for the whole heist, so the array index is
the guard's index for `seen(index)` and for every per-guard function below.

| Key | Type | Meaning | Sim source | New in phase 0 |
|---|---|---|---|---|
| `at` | Vector2 | Where it stands, in tiles | `Guard.at` | |
| `facing` | float | The way it faces, in radians | `Guard.facing` | |
| `cone` | float | The cone's whole arc, in radians | `Guard.cone` | |
| `near` | float | Near zone's reach, in tiles | `Guard.near` | yes |
| `mid` | float | Mid zone's reach, in tiles | `Guard.mid` | yes |
| `far` | float | Far zone's reach, in tiles; 0 for a role with no far zone | `Guard.far` | |
| `peripheral` | float | The corner of the eye's whole arc, in radians | `Guard.peripheral` | yes |
| `suspicion` | int | The meter, 0 to 1000 | `Guard.suspicion` | yes |
| `state` | String | One of the six states, by name | `Guard.state` (`sim::guard::State`) | |
| `down` | bool | Knocked out | `Guard.knocked_out` | |

The three ranges are the guard's **base** reach, before laws, the realm's
watch (×3/4 at realm level 2, ×7/10 at level 3: `REALM_WATCH`), light and
height scale them. A screen that draws zones on the ground uses the
per-tile zones of section 5, not these radii. The radii are for a cheap
outline: the thin cone for the guards that are not chosen (plan, direction
E).

**Cost:** one pass over the guards, one dictionary each. Nothing is
computed: every value is a field the simulation already holds.

**Shown working:**
- **The test.** The replay test above.
- **The shot.** `client/tests/shots/heist_suspicious.gd` plays the island
  fixture until a guard is Suspicious. It prints that guard's dictionary,
  then renders the moment with each guard's state over its head. It fails
  if no guard turns Suspicious within 900 ticks, or if the meter reads
  under 200. It printed:

  ```
  tick 69 guard 0 {"at": (6.5, 4.5), "facing": 1.5708, "cone": 0.785, "near": 2.0,
  "mid": 4.0, "far": 6.0, "peripheral": 1.92, "suspicion": 204, "state": "Suspicious",
  "down": false}
  ```

  At that moment guard 1 reads Investigating. The trial of plan section 9
  saw `suspicion` only at 0, so this is the first moment the meter is shown
  above 0.

## 3. The six states and the meter

The screen draws all six states (plan, direction E). It needs no new field
for them, but it does need the rules below, so that the meter and the icons
agree with what the guard does. The rules are `World::phase_states`,
`World::enter`, `World::lure` and `World::land` in `sim/src/lib.rs`, and
the constants in `sim/src/lib.rs`, `sim/src/guard.rs` and
`sim/src/heist.rs`. The screen reads them from this section and does not
compute them: they change only with a rules version, and then this section
changes with them. A tick is 1/30 s (`TICKS_PER_SECOND`).

**Rank.** Each state has a rank (`guard::State::rank`): Unaware and
Returning 0, Suspicious 1, Investigating and Searching 2, Alerted 3. A rise
to a higher rank happens at once; a fall waits (below). A guard that is not
awake (`Guard::awake`: knocked out or stunned) changes no state.

**The states:**

| `state` | Enters when | Leaves when |
|---|---|---|
| `Unaware` | The start; a Suspicious guard whose meter is under 200; a Returning guard at the end of its walk home | It rises, as below |
| `Suspicious` | An Unaware or Returning guard's meter reaches 200 (`SUSPICIOUS_AT`) | Its meter is under 200 and it has been Suspicious 15 ticks: Unaware. Or it rises |
| `Investigating` | Any of: its meter reaches 600 (`INVESTIGATING_AT`) while below rank 2; it hears a sound while below rank 2; it is lured (an illusion or a sound on a tile, `lure`) while not Alerted, a Searching guard included; the alarm spreads to it while below rank 2 (below) | It has reached the spot, searched it for 300 ticks (`SEARCH_SPOT_TICKS`; 600 from alarm level 3), and its meter is under 200: Returning. It never falls to Suspicious. Or its meter reaches 1000: Alerted |
| `Alerted` | Its meter reaches 1000 (`ALERTED_AT`, also `SUSPICION_MAX`), from any state | It has been Alerted 15 ticks and did not see the crew this tick: Searching |
| `Searching` | An Alerted guard that lost the crew (above); or, once, when the alarm reaches level 6 (`ALL_SEARCH_AT`), every awake guard that is not Alerted or Searching | It has been Searching 600 ticks (`SEARCHING_TICKS`): Returning. Or its meter reaches 1000: Alerted. Or it is lured: Investigating |
| `Returning` | An Investigating guard done with its spot, or a Searching guard done searching (above). It walks back to its post | It reaches its post: Unaware. It rises as an Unaware guard does |

**Three ways in that are not the meter.** Each puts a guard in
Investigating whatever its meter reads:

- **Hearing.** A guard on a tile a crew member's sound reached this tick
  (`Guard.heard`, set by `phase_noise`), while Unaware, Suspicious or
  Returning.
- **A lure.** `lure`: an illusion or a sound placed on a tile. An
  Investigating guard turns to the new tile instead; an Alerted guard is
  not fooled.
- **The alarm's spread.** When a guard enters Alerted, every other guard
  not knocked out within the spread reach of it (4 m, `SPREAD_METRES`;
  twice that from alarm level 4; laws scale it through `AlarmRange`) is
  queued. 15 ticks later (`SPREAD_DELAY_TICKS`) each one still awake and
  below rank 2 enters Investigating, toward that tile. A spread never
  makes a guard Alerted.

**Under Delay** (the law behind `EffectDelaySeconds`), every rise, on the
meter, by hearing, by a lure or by a spread, is queued and lands that many
ticks later, unless the guard has risen as far by then. Falls are not
delayed, and neither is the alarm's level 6.

**The meter** (`suspicion`, 0 to 1000):

- **How it fills.** Each tick, in `phase_perception`, a guard adds up what
  it notices of each crew member it sees (`World::noticed`). For each one,
  by zone: 67 near, 33 mid, 12 far (`FILL_NEAR`, `FILL_MID`, `FILL_FAR`),
  multiplied by:
  - ×1/2 crouched, ×7/4 running (`CROUCHED`, `RUNNING`);
  - ×1/2 on an unlit tile (`UNLIT`);
  - ×1/2 in the corner of the eye (`PERIPHERAL`);
  - ×5/4 for a crew member on Scree within 4 tiles (`grid::SCREE_FILL`);
  - the laws' `SuspicionFill` factor at the crew member's tile;
  - ×3/5 at realm level 1, the realm's watch (`REALM_WATCH`, §12.17); ×1
    from realm level 2 up.

  The product is rounded down once, at the end (`zone × num / den`).
  A Lantern Glare counts as at least a near sighting (67, which the realm's
  watch does not scale) for every guard within 4 m of its tile, 8 m from
  alarm level 4 (`glare_reach`, `SPREAD_DOUBLED_AT`); the laws that widen
  the alarm leave that reach alone. The sum is capped at 1000.
- **How it falls.** Only on a tick with nothing noticed: by 20
  (`DECAY_PER_TICK`), times the laws' `SuspicionDecay` factor, halved from
  alarm level 1 (`DECAY_HALVED_AT`). It stops at 0.
- **The landing.** At tick 0, a landing that is not hidden (not on a fog
  bank or tall grass, not unlit) lifts the meter of every awake guard within
  the landing's reach (`noise::field` from the landing tile) to at least
  250 (`heist::LANDING_SUSPICION`). That guard is Suspicious, not
  Investigating, and its meter falls from there like any other.
- **Hearing, lures and spreads set no meter value.**

**What follows for the screen:**

- **The meter alone never skips Suspicious at the base rates.** The most a
  tick adds is three crew members running in the near zone: 3 × 117 = 351
  from realm level 2 up (3 × 70 = 210 at level 1), less than the 401 from
  199 to 600. From realm level 2 up, one running crew member in the near
  zone (117 a tick) takes a meter from 0 to Suspicious on its second tick
  and to Investigating on its sixth, so Suspicious shows for four ticks. At
  realm level 1 the same crew member adds 70 a tick (67 × 7/4 × 3/5,
  rounded down): Suspicious on its third tick, Investigating on its ninth,
  so Suspicious shows for six ticks. Scree and
  laws that raise `SuspicionFill` can make a single tick cross both
  thresholds; the screen draws the state it is given and never animates
  the icon through Suspicious to catch up.
- **Investigating can start with any meter.** Hearing, a lure or a spread
  puts a guard in Investigating with its meter where it was, often 0.
- **The state is not a function of the meter.** An Investigating guard
  whose meter has emptied stays Investigating until its search is done. An
  Alerted guard stays Alerted while it sees the crew, and for at least 15
  ticks, whatever the meter reads. A Searching
  or Returning guard can read any value. The icon follows `state`; the
  meter follows `suspicion`.
- **The landing shows.** Guards within earshot of the landing open the
  heist Suspicious at 250 and fall to Unaware once the meter is under 200
  and 15 ticks have passed.

## 4. What the screen already has

These functions are not new, and phase 1 keeps them as they are. They are
listed so the spec is the one place to look.

**Per tile, row by row** (one entry per tile, read once a heist unless
noted):

| Function | Type | Meaning | Sim source | Cost |
|---|---|---|---|---|
| `size()` | Vector2i | Grid width and height | `Grid.width`, `Grid.height` | O(1) |
| `features()` | PackedByteArray | 0 open, else 1 + `sim::grid::Feature` code | `Grid::feature` | O(tiles) |
| `facings()` | PackedByteArray | 0 N, 1 E, 2 S, 3 W, 255 none | `Grid::facing` | O(tiles) |
| `surfaces()` | PackedByteArray | 0 plain, 1 gravel, 2 water, 3 moss | `Grid::surface` | O(tiles) |
| `heights()` | PackedByteArray | Height in levels | `Grid::height` | O(tiles) |
| `walls()` | Array[Vector2i] | Crystal walls up **this tick** | `Grid::is_raised` | O(tiles) |
| `tunnels()` | Array[Vector2i] | Mouth pairs, the lower first | `Grid::tunnel_exit` | O(tiles) |

**Per actor, each tick:**

| Function | Type | Keys | Sim source | Cost |
|---|---|---|---|---|
| `crew()` | Array[Dictionary] | `at` Vector2, `role` String, `carried` int, `carry` int, `health` int, `standing` String (Active, Down, Caught, Out, Gone), `gait` String (Walk, Crouch, Run), `kind` String, `uses` int, `ready` bool | `World.raiders` | O(crew) |
| `guards()` | Array[Dictionary] | Section 2 | `World.guards` | O(guards) |
| `wards()` | Array[Dictionary] | `at`, `kind`, `level`, `live` | `World.wards` | O(wards) |
| `pylons()` | Array[Dictionary] | `at`, `standing`, `law`, `school` | `World.laws` | O(laws) |
| `vault()` | Dictionary | `at`, `health`, `exposed`, `open` | `World.vault` | O(1) |
| `alarm()` | int | Alarm level, 0 to 6 | `World.alarm` | O(1) |
| `alarm_steps()` | Array[Dictionary] | One entry per alarm level reached so far, in order: `level` int (1 to 6), `tick` int (the tick it rose), `cause` String (`Clock`: the time step; `Found`: a knocked-out guard was found; `Bell`: a bell post rang), `at` Vector2i (the bell's tile, or the found guard's tile; absent when not known, as when two bodies are found), `guard` int (the found guard's index; absent when not known). Only reads; added on 8 December 2026 (plan section 12, D33, an addition under section 9). It steps nothing and changes no replay byte. Known limits: a found guard's tile is read as the guard lies now, so a client reads it when the level rises; a bell's ring is timed by the sheet's Delay now, so a Delay that came or went after a bump can name the wrong cause; a level the log cannot tell apart reads `Clock` | `World.log` (`Event::Alarm`, `Event::Bell`), `World.alarm_from`, `World.sheet` (Delay), `Guard.knocked_out`, `Guard.found`, `Guard.at` | O(events) |

**Sight and noise today:**

| Function | Type | Meaning | Sim source | Cost |
|---|---|---|---|---|
| `seen(index)` | PackedInt32Array | Tile indices guard `index`'s cone reaches: walls, height and laws included, the corner of the eye left out; empty for a sleeping or stunned guard | `World::seen_tiles` | O(tiles × sight line); 9.9 µs a guard (section 8) |
| `landing_reach()` | int | Walked tiles a landing is heard across | `World::landing_reach` | O(1) |
| `landing_marks()` | Array[Dictionary] | `at`, `covered`: whether a landing there goes unheard, from the terrain alone | `Island::landing_covered` | O(edge tiles) |

## 5. Phase 1 additions: sight on the ground

Direction E draws three zones for the chosen or nearest guard, and shows
hiding places and unlit tiles. `seen(index)` gives one set of tiles, with no
zones. The base radii of section 2 are not what decides: laws scale the
zones, the realm's watch shortens them (×3/4 at realm level 2, ×7/10 at
level 3, in `sight_at`), light bands double or halve them, higher ground
stretches the far zone and lower ground removes it. These rules are private to the simulation
today. So the screen needs them per tile, from the simulation, the way
`seen()` does.

### `zones(index) -> PackedByteArray`

One byte per tile, row by row, for guard `index`:

- **Bits 0 and 1, the zone:** 0 not seen, 1 near, 2 mid, 3 far.
- **Bit 2:** set when the tile is seen only from the corner of the eye,
  at half the fill rate.

It is empty for a sleeping or stunned guard, or an index out of range.

- **Sim source.** A new pub `World::sight_zones(gi) -> Vec<u8>` in
  `sim/src/lib.rs`. It puts each tile's centre through the same geometry
  `noticed()` uses: `sees_geometry`, `below_sight`, `line_clear`,
  `sight_at` and `outer_zone`.
  - The zone tests move out of `noticed()` into one private helper that
    both call, so the drawing cannot disagree with the rule. This is the
    same promise `seen_tiles` makes.
  - The tiles with a non-zero zone and bit 2 clear must equal
    `seen_tiles(gi)`; a sim test asserts it.
- **What it does not include.** The crew-dependent hides, which depend on
  who stands where: Stillness, a still crew member in tall grass or a bush,
  Mirage, a tunnel. They are the cover flags below.
- **Cost.** Section 8. About the cost of `seen()`, which it replaces for
  the chosen guard. Called for one guard, on a change of guard or of tick
  group, not every frame.

### `cover() -> PackedByteArray`

One byte of flags per tile, row by row, **this tick**:

| Bit | Set when | Sim source |
|---|---|---|
| 0 | Unlit: the fill is halved | `World::unlit(tile) && !World::lantern_lit(tile)` |
| 1 | Lit by a lantern post: nothing hides there | `World::lantern_lit` |
| 2 | Hides a still crew member: tall grass, a bush (it hides while one crew member stands in it) | `Grid::feature` |
| 3 | Hides anyone beyond some tiles: a thicket, a shade canopy, steam | `Feature::hides_beyond` |
| 4 | Hides now: a still crew member standing here this tick is hidden by the tile's feature, with the bush rule applied (a bush hides while one crew member stands in it). Added on 1 December 2026 (plan section 12, D23) | the cover check `noticed()` makes, moved into a pub helper that `noticed()` calls (3D3-DT1-cover): `World::hides_still(tile, false)` |

- **Why the simulation.** "Unlit" changes with the tick: Flicker's bright
  and dark seconds, Tempest's lightning and the bands of Northern lights.
  The client cannot know it from `features()`.
- **The hide distance** for bit 3 is `hides_beyond()` less
  `World::hiding_tiles()` (the Hush harmony and Iron bell), so a phase 1
  key gives it per tile only if the markers track asks for it. The default
  is the flag alone.
- **Bit 2 is the feature alone.** It is set on every tall grass and bush
  tile. Whether a bush hides depends on how many crew members stand in it,
  which `noticed()` checks. The client does not count the crew itself: it reads bit 4, which applies that rule (D23, an addition under section 9).
- **Bit 4 is the tile's, for a guard on another tile** (3D3-DT1-cover).
  `World::hides_still(tile, guard_here)` is the check `noticed()` makes for
  a still crew member, and `cover()` asks it with `guard_here` false. Tall
  grass sets it; a guard who walks into the tile sees the crew member there,
  which bit 4 does not show. A bush sets it while no more than one active
  crew member stands in it: one crew member alone there is hidden, an empty
  bush is set (whoever steps in is alone), and a bush with two is clear. On
  a bush with one crew member in it, bit 4 is about that crew member: a
  second one stepping in shows both. Inside a lantern's light (bit 1) bit 4 is clear. A thicket,
  a shade canopy and steam hide only beyond some tiles, which depends on the
  guard, so they stay bit 3 and never set bit 4. Bit 4 does not include the
  stillness law, a tunnel or Mirage: they are not the tile's.
- **Bit 1 includes an ember vent's burst**, which `lantern_lit` counts as
  light for its second.
- **Sim source.** A new pub `World::cover_tiles() -> Vec<u8>`, made public
  over the existing private `unlit` and `lantern_lit`.
- **Cost.** O(tiles × lanterns), once a tick group.

## 6. Phase 1 additions: noise

Plan section 14 leaves "how noise should reach the client" to this spec.
The decision is below.

### What decides how far a sound carries

The noise phase (`World::phase_noise`, `sim/src/lib.rs`) computes a reach in
walked tiles for each crew member that makes a sound this tick.

1. **The sound.**
   - A break is 5 m, a landing 2, 3 or 4 m, and a mushroom bounce its own.
   - Otherwise the gait: crouched 1 m, walking 2.5 m, running 4.5 m
     (`noise::Sound::half_metres`).
   - A dragged body is crouched; standing still is silent.
2. **What it is walked on.** Gravel and water carry further, moss less
   (`Surface::carry`).
3. **The laws.** The zoned `NoiseRadius` factor at the source tile.
4. **The alarm.** From level 2, 1 m further, except a crouched step on moss
   (`alarm_noise_extra`).
5. **Chords.**
   - Deep sleep takes steps off a footstep.
   - Iron bell adds 2 tiles.
   - Wild hunt silences running: not a reach, but a skip. `phase_noise`
     leaves a running footstep out with `continue` before it computes any
     reach, so no tile hears it, not even the crew member's own.
6. **Spreading.** `noise::field` spreads that reach over walkable tiles,
   breadth first, the way the crew walks.
7. **Hearing.** A guard standing on a reached tile hears it and turns along
   `noise::way_around`.

### The decision: the simulation computes it; the client draws it

- **What the client does not do.** It does not rebuild the reach from
  `landing_reach()` and `surfaces()`. That would copy seven rules into
  GDScript, and they would drift the first time a law changed.
- **What the client does instead.** It asks for the tiles a sound would
  reach, with the same function the noise phase uses.

**The simulation's side.** A new pub
`World::sound_reach(tile, sound) -> u16` in `sim/src/lib.rs`:

- It holds steps 2 to 5 above, moved out of `phase_noise` unchanged.
- `phase_noise` then calls it, so a preview and the real sound cannot
  disagree.
- Wild hunt's skip stays in `phase_noise`, before `sound_reach` is called.
  A reach of 0 is not silence: `noise::field` with reach 0 still reaches
  the source tile, so a guard on it would hear.
- The golden replay tests (`cargo test` in `sim/`) must pass unchanged.
  That is the test that the move changed no rule.

**The extension's side:** `noise(x, y, gait) -> Dictionary`.

| Key | Type | Meaning |
|---|---|---|
| `reach` | int | Walked tiles the sound carries, from `sound_reach` |
| `tiles` | PackedInt32Array | Tile indices it reaches, from `noise::field` |
| `steps` | PackedByteArray | Steps to each of `tiles`, the same order, capped at 255 |
| `heard_by` | PackedInt32Array | Indices of the awake guards standing on a reached tile |

- **Arguments.** `gait` is 0 walk, 1 crouch, 2 run, as `give`'s gait
  command takes it. A tile off the grid or not standable gives `reach` 0
  and empty arrays, and so does a run under Wild hunt: `noise()` makes
  `phase_noise`'s skip check first.
- **Cost.** One `sound_reach` (O(1)) and one `noise::field`
  (O(reached tiles)): 1.0 µs on the example island (section 8). Cheap
  enough to call on every change of the order's target tile.
- **What it is for.** Direction F's "how far the noise will carry". With
  `x, y` at a crew member's tile and its gait, it is also the ring a
  running crew member leaves during play.

### A live key for guards that heard

Phase 1 adds `heard` to `guards()`: a Vector2i, the tile of the sound the
guard heard this tick, or absent. It explains a guard's turn toward a sound
on screen.

- **Sim source.** `Guard.heard`, private today. A pub getter
  `Guard::heard()` is the whole change.
- **Cost.** O(1) per guard.

## 7. Phase 1 additions: order previews

Direction F draws the path before an order is confirmed and marks where on
it the crew will be seen.

### `route(actor, x, y) -> Array[Vector2i]`

The tiles crew member `actor` would walk if ordered to `(x, y)` now, in
order, from the first tile after its own to `(x, y)`: its own tile is left
out, as in `path::Route`. It is empty when it is already there or when
there is no way there (`MoveTo` then leaves it standing). Inside a tunnel
it is at least the far mouth, which the crew member walks out to first
whatever the target, as `MoveTo` does.

- **Sim source.** A new pub
  `World::route_for(&self, ri, to) -> (Vec<TileIndex>, bool)`: the route,
  and whether it crosses a wall. It holds the route choice that the
  `MoveTo` command makes today, moved out unchanged:
  - from the far mouth when the crew member is inside a tunnel;
  - `path::find_over_wall` while it holds a wall pass;
  - `path::find_through` otherwise;
  - no re-aiming of a target inside a wall.

  It takes `&self` and changes nothing. Today `MoveTo` spends the wall
  pass inside the route choice (`raider.wall_pass &= !used` after
  `find_over_wall`); after the move, `MoveTo` calls `route_for` and spends
  the pass itself from the returned `bool`, so a preview never uses it up.
  The drawn path is the walked one. The golden
  replay tests must pass unchanged.
- **Cost.** One path search: O(tiles) at most.

### `foresee(actor, x, y, ticks) -> Dictionary`

What happens if `actor` is ordered to `(x, y)` now and the heist runs on
for `ticks` ticks with no other order.

- **How.** A dry run on a copy of the world: `World` is `Clone`. The
  extension:
  1. clones `w()`;
  2. gives the `MoveTo` on the copy;
  3. steps the copy up to `ticks` times;
  4. after each step, asks `World::noticed(gi, actor)` for every guard;
  5. drops the copy.

  The heist's own world, its command log and its replay are never touched.
  The answer is exact: the copy runs the same rules, guard turns and
  routes, and the simulation is deterministic.

| Key | Type | Meaning |
|---|---|---|
| `seen_tick` | int | Ticks from now until a guard first notices the crew member, or -1 |
| `seen_at` | Vector2i | The tile it is noticed on (from `noticed`), absent if `seen_tick` is -1 |
| `seen_by` | int | That guard's index, absent if `seen_tick` is -1 |
| `heard_tick` | int | Ticks from now until a guard first hears it (`Guard::heard()`), or -1 |
| `arrives` | int | Ticks from now until it stands on `(x, y)`, or -1 within `ticks` |

- **The limit.** `ticks` is capped at 300 (10 seconds). The run stops early
  once all of `seen_tick`, `heard_tick` and `arrives` are known.
- **Reading the answer** (3D3-DT1-orders; this spells out the steps above
  and adds no rule):
  - `x` and `y` are whole tiles, for `route()` and `noise()` too. The
    order is given at the tile's centre, as a tap gives it.
  - The copy is read before its first step and after each, so a count of 0
    means "true now": `arrives` 0 for the tile it stands on.
  - `seen_tick` k means `noticed` answers on the world after k ticks. The
    next tick's perception counts that sighting toward the meter, after
    that tick's laws have run.
  - Guards are asked in index order, and the lowest index that notices is
    `seen_by`.
  - `heard_tick` reads `Guard::heard()`, the nearest sound a guard heard
    that tick. Another crew member's sound nearer the guard is the one it
    names, so it can mask this one.
  - `heard_tick` matches the tile the guard heard: another crew member
    on the same tile (crew pass through one another) also sets it. Rare,
    and left as it is.
  - Every key is -1, and `seen_at` and `seen_by` are absent, for a crew
    member or tile that is not there, or an order the replay's own `give`
    would refuse: the clock no longer takes it, the replay has no room
    left, or a universe heist has not landed yet.
  - On a replay opened with `load`, the log already holds the heist's
    later orders, and the copy plays them as the real run would.
- **One limit on "exact"** (3D3-DT1-orders): across a universe the copy is
  the current realm's world, `w()`, and the dry run does not cross a rift.
  An answer that needs the crew to pass a rift within `ticks` is the
  answer for this realm alone, and the markers track should not draw past
  a rift from it.
- **Cost.** One clone (0.6 µs) plus up to `ticks` steps (2.3 µs each), on
  the example island (section 8): about 0.7 ms at the cap.
  - That is too much for every frame, and enough for every change of the
    target tile.
  - The markers track calls it on that change, not per frame.
  - Larger islands scale with tiles and actors. Phase 1 measures it on the
    pilot realm's largest island before relying on it: under 1 ms on
    average and 2.47 ms at worst, on its two largest levels (section 8,
    3D3-DT1-orders).
- **Why a dry run, not a formula.** The moment of being seen depends on
  guards turning, patrolling and hearing while the crew walks. A formula
  over today's cones would be wrong as soon as a guard moves. The dry run
  is right by construction and needs no new rule in the simulation.

### Not added: the reasons for being seen

`Guard.interest` (the tile it investigates) and `Guard.saw` (whether it saw
the crew this tick) are public in the simulation. The markers can use them
for "why" marks, but no screen of the plan draws them yet. They are not
added. When a phase 1 task asks for them, they are additive keys of
`guards()`: `interest` Vector2i, absent if none, and `saw` bool.

## 8. Costs, measured

These were measured on this container on 25 November 2026:

- **The build.** The simulation in release, a temporary benchmark (not
  committed).
- **The island.** The example island: 144 tiles and 2 guards.
- **The heist.** A crew of 3, stepped 3000 ticks with no orders.

| Operation | Time | Used by |
|---|---|---|
| `World::step`, one tick | 2.3 µs | `foresee` |
| `World::clone` | 0.6 µs | `foresee` |
| `World::seen_tiles`, one guard | 9.9 µs | `seen()`, `zones()` |
| `noise::field`, reach 20 | 1.0 µs | `noise()` |

**Caveats:**

- **The real build is slower.** The extension adds the dictionary building
  and the GDScript boundary on top: O(entries), small next to the above.
- **Islands vary in size.** A realm's heist island is larger than the
  example. Every cost above is linear in tiles, except `seen_tiles`, which
  is tiles × sight line. Phase 1's first task on `zones()` and `foresee()`
  re-measures them on the pilot realm's largest island, in the client's
  build.

### `zones()` on the pilot realm's largest island (3D3-DT1-sight)

Measured on this container on 1 December 2026:

- **The build.** The extension crate in its release profile, the profile
  `client/build.sh` builds the client with; a temporary benchmark (not
  committed) calling the extension's own `zones()` body.
- **The island.** The pilot realm is the Heart. Its largest island is realm
  level 5, 14 × 14 = 196 tiles (`Island::generated(seed, 5)`, seeds 1 to 8).
  The slice's level-3 island (12 × 12 = 144 tiles) is measured beside it.
- **The heist.** A crew of 3 landed, `MIN_TICKS` stepped, every guard timed
  every 10th tick. Each figure is the best of 5 calls, so the mean is
  of quiet calls.

| Operation | Island | Mean | Worst | Used by |
|---|---|---|---|---|
| `World::sight_zones`, one guard | level 5, 196 tiles | 15.8 µs | 30.1 µs | `zones()` |
| `World::sight_zones`, one guard | level 3, 144 tiles | 12.2 µs | 33.1 µs | `zones()` |
| `World::cover_tiles` | level 5, 196 tiles | 1.0 µs | — | `cover()` |
| `World::cover_tiles` | level 3, 144 tiles | 0.8 µs | — | `cover()` |

- **What it means.** One `zones()` call costs well under 0.1 ms. It is
  called for one guard, on a change of guard or of tick group, so it needs
  no cache.
- **Not included.** The GDScript boundary: copying the bytes into a
  `PackedByteArray`, O(tiles), small next to the above.

### `foresee()` on the pilot realm's largest island (3D3-DT1-orders)

Measured on this container on 1 December 2026:

- **The build.** As for `zones()` above: the extension crate in its release
  profile, and a temporary benchmark (not committed) calling the
  extension's own `foresee()` body.
- **The islands.** As above: realm level 5 (196 tiles, the largest) and
  level 3 (144 tiles), seeds 1 to 8.
- **The calls.** A crew of 3 landed. Every 300th tick from tick 30, each
  crew member is foreseen to five tiles (the four corners one tile in, and
  the centre) at the cap of 300 ticks: 1,680 calls an island level. Each
  figure is the best of 3 calls. "Full length" counts the calls that did
  not stop early, that is, ran all 300 ticks or to the clock.

| Calls | Island | Mean | Worst |
|---|---|---|---|
| All, 300-tick cap | level 5, 196 tiles | 0.75 ms | 1.17 ms |
| Full length (1,544 of 1,680) | level 5, 196 tiles | 0.75 ms | 1.17 ms |
| All, 300-tick cap | level 3, 144 tiles | 0.81 ms | 2.47 ms |
| Full length (1,328 of 1,680) | level 3, 144 tiles | 0.83 ms | 2.47 ms |

- **What it means.** At its cap `foresee()` stays under the 4 ms the
  phase 3 card sets, with room to spare, on both islands. As section 7
  says, it is called on a change of the target tile, not every frame.
- **Level 3's worst call.** The means of the two levels are close; one
  level-3 call cost 2.47 ms. Its cause was not looked into; it is still
  under the 4 ms bar.
- **Not included.** The GDScript boundary: building the dictionary, O(1).

## 9. Freeze rules

From the end of phase 0:

- **Additive only.** A key or a function is added; none is renamed, retyped
  or removed. A consumer that ignores an unknown key keeps working.
- **No change to the stored replay.** No field of this spec is written into
  `Heist`. A function that needs the future copies the world (`foresee`),
  and never steps or gives orders to the heist's own world.
- **Moves, not new rules.** Every sim change named here moves existing code
  into a pub function and calls it from where it was:
  - `sight_zones` and the zone helper;
  - `cover_tiles`;
  - `sound_reach`;
  - `route_for`;
  - `Guard::heard()`;
  - `World::silent()` and `Gait::from_command`, moved from existing code by 3D3-DT1-orders (listed on 1 December 2026, the overseer's answer to LEAD-OV6);
  - `World::hides_still`, the tall grass and bush check moved out of `noticed()` by 3D3-DT1-cover for `cover()`'s bit 4 (plan section 12, D23).

  `alarm_steps()` (plan section 12, D33) needs no sim change: it reads the
  event log and fields that are already pub.

  The simulation's golden replay tests and the extension's byte-for-byte
  test must pass unchanged on each.
- **A new need is a request.** A track that needs a field not listed sends
  a request to the data track, which adds it here first and then in the
  code.
- **Units stay.** Tiles, radians, row-major indices, and states by their
  `sim::guard::State` name.

## 10. Who reads what

| Function | Read by | For |
|---|---|---|
| `guards()` | Markers and stealth (`fx_*.gd`, `overlay_hud.gd`); camera and framing (`world_view.gd`, nearest guard) | Meter, state icon, thin cone, framing rule |
| `zones(index)` | Markers and stealth (`fx_ground.gd`) | The three zones of the chosen guard |
| `cover()` | Markers and stealth (`fx_ground.gd`) | Hiding places and unlit tiles |
| `noise(x, y, gait)` | Markers and stealth (`fx_*.gd`) | How far an order's noise carries |
| `route(actor, x, y)` | Markers and stealth (`fx_*.gd`), with `world_view.gd` for input | The order's path |
| `foresee(actor, x, y, ticks)` | Markers and stealth (`fx_*.gd`) | Where on the path the crew is seen |
| `alarm_steps()` | Markers and stealth (`stealth_alarm.gd`) | Each alarm rise's cause, pinged at its place in the world or from the alarm panel |
| `seen(index)` | Kept for current users; `zones()` replaces it for drawing | — |
