//! The ext's own checks, on plain Rust types: Godot's types need the engine
//! at run time, so these drive `RulebornReplay` through its fields and the
//! methods that take and return integers.

use super::RulebornReplay;
use ruleborn_sim as sim;
use sim::island::Island;
use sim::replay::{Heist, Kind, MAX_HEIST_BYTES};
use sim::universe::{LinkKind, Universe};
use sim::World;

/// A heist to be played on `island`, as `start` makes one.
fn played(island: Island, seed: u64, ticks: u32, crew: u8) -> RulebornReplay {
    let heist = Heist { seed, island: island.digest(), rules: sim::rules_version(), ticks, crew, era: None,
                        manifest: None, commands: Vec::new(), checksums: Vec::new() };
    RulebornReplay { world: Some(World::from_island(&island, &heist)), heist: Some(heist), island: Some(island),
                     mismatch: 0, agreed: 0, era: None, universe: None, entry: (0, false), crossing: None }
}

/// A heist across two realms, the Heart and one outer realm a stone link
/// away, as `start_universe` makes one: nothing landed yet.
fn across(seed: u64, crew: u8) -> (RulebornReplay, Universe, Vec<Island>) {
    let (heart, outer) = (Island::example(), Island::generated(2, 1));
    let u = Universe { realms: vec![(0, heart.digest()), (1, outer.digest())], links: vec![(LinkKind::Stone, 1, 0)],
                       flicker: 0, faults: Vec::new() };
    let islands = vec![heart, outer];
    let mut r = played(islands[0].clone(), seed, sim::universe::clock_ticks(0), crew);
    r.heist.as_mut().unwrap().island = u.digest();
    r.universe = Some((u.clone(), islands.clone()));
    (r, u, islands)
}

/// A tile's centre, at 1/256 of a tile, as a command aims at it.
fn aim(x: u8, y: u8) -> (i64, i64) {
    (x as i64 * 256 + 128, y as i64 * 256 + 128)
}

/// Steps `r` to `tick`.
fn step_to(r: &mut RulebornReplay, tick: u32) {
    while r.w().unwrap().tick < tick && r.step() {}
}

#[test]
fn sim_2_the_single_island_recorder_never_returns_a_replay_over_2_kb() {
    // Audit finding SIM-2 (docs/security/audit-2026-11/sim.md), on the
    // device: sim.md's honest long heist, given as a player's taps.
    let island = Island::example_open();
    let side = island.side() as u32;
    let (lx, ly) = island.landings()[0];
    let mut r = played(island.clone(), 7, sim::MAX_TICKS, 3);
    let (x, y) = aim(lx, ly);
    assert!(r.give(0, Kind::Land as i64, x, y), "the landing");
    let mut refused = 0;
    for i in 0..180u32 {
        step_to(&mut r, 30 + i * 37);
        let (x, y) = aim(((i * 3) % side) as u8, ((i * 7) % side) as u8);
        if !r.give((i % 3) as i64, Kind::MoveTo as i64, x, y) {
            refused += 1;
        }
    }
    let bytes = r.recorded();
    assert!(!bytes.is_empty() && bytes.len() <= MAX_HEIST_BYTES,
            "the device recorded a {}-byte replay (limit {MAX_HEIST_BYTES})", bytes.len());
    assert!(refused > 0, "the device took every command, past the replay's limit");
    let heist = Heist::decode(&bytes).expect("the replay reads");
    assert!(sim::verify_on(&island, &heist).is_ok(), "the server accepts it: {:?}",
            sim::verify_on(&island, &heist).err());
}

#[test]
fn sim_2_the_single_island_recorder_refuses_a_log_over_2_kb() {
    // A log past the limit however it got there (here straight into the
    // world, as no tap can): no replay rather than one the server refuses.
    let island = Island::example_open();
    let side = island.side() as i16;
    let (lx, ly) = island.landings()[0];
    let mut r = played(island, 7, sim::MAX_TICKS, 3);
    let world = r.world.as_mut().unwrap();
    assert!(world.give(0, Kind::Land, lx as i16 * 256 + 128, ly as i16 * 256 + 128));
    for i in 0..400i16 {
        assert!(world.give((i % 3) as u8, Kind::MoveTo, (i * 3) % side * 256 + 128, (i * 7) % side * 256 + 128));
    }
    let bytes = r.recorded();
    assert!(bytes.is_empty(), "the device recorded a {}-byte replay (limit {MAX_HEIST_BYTES})", bytes.len());
}

#[test]
fn sim_2_the_universe_recorder_never_returns_a_replay_over_2_kb() {
    // SIM-2 across a universe: a long heist through the outer realm on the
    // lease's clock for one link, a walk every 20 ticks.
    let (mut r, u, islands) = across(7, 3);
    let ticks = sim::universe::clock_ticks(1);
    assert!(r.preview(1, false, ticks as i64), "the outer realm on show");
    let outer = &islands[1];
    let side = outer.side() as u32;
    let (lx, ly) = outer.landings()[0];
    let (x, y) = aim(lx, ly);
    assert!(r.give(0, Kind::Land as i64, x, y), "the landing");
    assert!(r.crossing.is_some());
    let mut refused = 0;
    for i in 0..230u32 {
        step_to(&mut r, 10 + i * 20);
        let (x, y) = aim(((i * 3) % side) as u8, ((i * 7) % side) as u8);
        if !r.give((i % 3) as i64, Kind::MoveTo as i64, x, y) {
            refused += 1;
        }
    }
    let bytes = r.recorded();
    assert!(!bytes.is_empty() && bytes.len() <= MAX_HEIST_BYTES,
            "the device recorded a {}-byte replay (limit {MAX_HEIST_BYTES})", bytes.len());
    assert!(refused > 0, "the device took every command, past the replay's limit");
    let heist = Heist::decode(&bytes).expect("the replay reads");
    assert!(sim::universe::verify_universe(&u, &islands, &heist).is_ok(), "the server accepts it: {:?}",
            sim::universe::verify_universe(&u, &islands, &heist).err());
}

#[test]
fn cli_23_give_refuses_what_its_casts_would_wrap() {
    // Audit finding CLI-23 (docs/security/audit-2026-11/client.md): `give`
    // narrowed its integers with `as`, so an actor of 256 was actor 0, a
    // kind of 256 a walk, and a position past i16 a different tile.
    let island = Island::example_open();
    let (lx, ly) = island.landings()[0];
    let mut r = played(island, 7, sim::MAX_TICKS, 3);
    let (x, y) = aim(lx, ly);
    assert!(r.give(0, Kind::Land as i64, x, y), "the landing");
    let at = r.w().unwrap().commands().len();
    let wrapped = [
        ("actor 256", 256, Kind::MoveTo as i64, x, y),
        ("actor -1", -1, Kind::MoveTo as i64, x, y),
        ("actor 16, which the replay cannot carry", 16, Kind::MoveTo as i64, x, y),
        ("kind 256", 0, 256, x, y),
        ("kind -256", 0, -256, x, y),
        ("x past i16", 0, Kind::MoveTo as i64, 65_536 + x, y),
        ("y past i16", 0, Kind::MoveTo as i64, x, -65_536 + y),
    ];
    let taken: Vec<&str> = wrapped.iter().filter(|w| r.give(w.1, w.2, w.3, w.4)).map(|w| w.0).collect();
    assert!(taken.is_empty(), "give took {taken:?}");
    assert_eq!(r.w().unwrap().commands().len(), at, "and logged nothing");
    assert!(r.give(2, Kind::MoveTo as i64, x, y), "an honest walk is still taken");
}

#[test]
fn cli_23_the_landing_refuses_what_its_casts_would_wrap() {
    let (mut r, _, islands) = across(7, 3);
    assert!(r.preview(1, false, sim::universe::clock_ticks(1) as i64));
    let (x, y) = aim(islands[1].landings()[0].0, islands[1].landings()[0].1);
    assert!(!r.give(0, Kind::Land as i64 + 256, x, y), "kind 267 is no landing");
    assert!(!r.give(0, Kind::Land as i64, 65_536 + x, y), "x past i16 is no tile");
    assert!(r.crossing.is_none(), "nothing landed");
    assert!(r.give(0, Kind::Land as i64, x, y), "the honest landing");
}

#[test]
fn cli_23_preview_refuses_a_clock_past_u32() {
    // `preview` narrowed the lease's clock with `as u32`: 2^32 + 4950 ticks
    // was a clock of 4950.
    let (mut r, _, _) = across(7, 3);
    let ticks = sim::universe::clock_ticks(1) as i64;
    assert!(!r.preview(1, false, (1i64 << 32) + ticks), "a clock past u32");
    assert_eq!(r.heist.as_ref().unwrap().ticks, sim::universe::clock_ticks(0), "the clock is unchanged");
    assert!(r.preview(1, false, ticks), "the lease's clock");
}

// 3D3-DT1-orders: noise(), route() and foresee() (data spec, sections 6 and
// 7), on their plain-type helpers.

/// The example island's heist with the crew landed and played to `tick`.
fn landed_at(tick: u32) -> RulebornReplay {
    let island = Island::example();
    let (lx, ly) = island.landings()[0];
    let mut r = played(island, 7, sim::MIN_TICKS, 3);
    let (x, y) = aim(lx, ly);
    assert!(r.give(0, Kind::Land as i64, x, y), "the landing");
    step_to(&mut r, tick);
    r
}

/// What happens when the order is really given, through the replay's own
/// `give` and `step`, read with `foresee`'s definitions: the world before the
/// first tick and after each.
fn observed(r: &mut RulebornReplay, actor: usize, x: u8, y: u8, ticks: i64) -> super::Foreseen {
    let (ax, ay) = aim(x, y);
    let mut out = super::UNFORESEEN;
    if !r.give(actor as i64, Kind::MoveTo as i64, ax, ay) {
        return out;
    }
    let to = r.w().unwrap().grid.index(x as u16, y as u16);
    for k in 0..=ticks {
        let w = r.w().unwrap();
        if out.seen_tick < 0 {
            if let Some((gi, at)) = (0..w.guards.len()).find_map(|gi| w.noticed(gi, actor).map(|(_, at)| (gi, at))) {
                let (sx, sy) = w.grid.coords(at);
                out = super::Foreseen { seen_tick: k, seen_at: Some((sx as i32, sy as i32)), seen_by: gi as i64, ..out };
                // Not only the same reading: the next tick's perception
                // really counts it, the guard named seeing someone.
                let mut next = w.clone();
                next.step();
                assert!(next.guards[gi].saw, "guard {gi} sees at tick {} after noticing at {k}", next.tick);
            }
        }
        let here = w.grid.tile_at(w.raiders[actor].at.x, w.raiders[actor].at.y);
        if out.heard_tick < 0 && here.is_some() && w.guards.iter().any(|g| g.heard() == here) {
            out.heard_tick = k;
        }
        if out.arrives < 0 && here == to {
            out.arrives = k;
        }
        if out.seen_tick >= 0 && out.heard_tick >= 0 && out.arrives >= 0 {
            break;
        }
        if k < ticks && !r.step() {
            break;
        }
    }
    out
}

#[test]
fn foresee_never_touches_the_heist_its_command_log_or_its_replay() {
    let mut r = landed_at(30);
    let before = r.recorded();
    let w = r.w().unwrap();
    let (tick, sum, log) = (w.tick, w.checksum(), w.commands().len());
    let side = w.grid.width as i64;
    let mut answered = 0;
    for i in 0..1_000i64 {
        let ticks = if i % 4 == 0 { 300 } else { i % 120 };
        let f = super::foreseen(r.w().unwrap(), i % 4, (i * 7) % (side + 2) - 1, (i * 11) % side, ticks);
        answered += (f.arrives >= 0) as u32;
    }
    assert!(answered > 0, "no call foresaw anything");
    let w = r.w().unwrap();
    assert_eq!((w.tick, w.checksum(), w.commands().len()), (tick, sum, log), "the world moved");
    assert_eq!(r.recorded(), before, "the replay's bytes changed");

    // And the rest of the heist plays out byte for byte as one never asked.
    let mut fresh = landed_at(30);
    for r in [&mut r, &mut fresh] {
        let (x, y) = aim(2, 8);
        assert!(r.give(0, Kind::MoveTo as i64, x, y));
        step_to(r, 400);
    }
    assert_eq!(r.recorded(), fresh.recorded(), "the calls changed what came after");
}

#[test]
fn foresee_tells_what_then_happens_when_the_order_is_given() {
    let side = Island::example().side() as u8;
    let (mut seen, mut arrived, mut heard, mut cases) = (0, 0, 0, 0);
    for start in [30u32, 90, 200] {
        for actor in 0..3usize {
            for (i, (x, y)) in [(2u8, 8u8), (side - 3, 2), (side / 2, side / 2), (1, side - 2), (side - 2, side - 2)]
                .into_iter()
                .enumerate()
            {
                let ticks = if i % 2 == 0 { 300 } else { 120 };
                let mut r = landed_at(start);
                let f = super::foreseen(r.w().unwrap(), actor as i64, x as i64, y as i64, ticks);
                let o = observed(&mut r, actor, x, y, ticks);
                assert_eq!(f, o, "crew {actor} to ({x}, {y}) from tick {start}");
                cases += 1;
                seen += (f.seen_tick >= 0) as u32;
                arrived += (f.arrives >= 0) as u32;
                heard += (f.heard_tick >= 0) as u32;
            }
        }
    }
    // The sweep must hold cases of each kind, or it proves nothing.
    assert!(seen >= 3 && seen < cases, "seen in {seen} of {cases}");
    assert!(arrived >= 3 && arrived < cases, "arrived in {arrived} of {cases}");
    assert!(heard >= 1, "heard in {heard} of {cases}");
}

#[test]
fn foresee_answers_minus_one_for_what_is_not_there() {
    let r = landed_at(30);
    let w = r.w().unwrap();
    let side = w.grid.width as i64;
    for (actor, x, y) in [(-1, 2, 8), (3, 2, 8), (99, 2, 8), (0, -1, 8), (0, side, 8), (0, 2, side), (0, 1 << 20, 0)] {
        assert_eq!(super::foreseen(w, actor, x, y, 300), super::UNFORESEEN, "{actor} to ({x}, {y})");
    }
    // Zero ticks reads the world as it is: crew 0 stands on its own tile.
    let at = w.grid.tile_at(w.raiders[0].at.x, w.raiders[0].at.y).unwrap();
    let (x, y) = w.grid.coords(at);
    assert_eq!(super::foreseen(w, 0, x as i64, y as i64, 0).arrives, 0);
    assert_eq!(super::foreseen(w, 0, 2, 8, -5), super::foreseen(w, 0, 2, 8, 0), "negative ticks are 0");
    assert_eq!(super::foreseen(w, 0, 2, 8, 10_000), super::foreseen(w, 0, 2, 8, 300), "the cap is 300");
    // An order the clock no longer takes.
    let mut late = w.clone();
    late.clock = late.tick;
    assert_eq!(super::foreseen(&late, 0, 2, 8, 300), super::UNFORESEEN);
}

#[test]
fn foresee_refuses_every_order_the_replays_give_would_refuse() {
    // A preview and the real tap cannot differ: where the replay's own
    // `give` refuses the move, `foresee` answers -1 everywhere, though the
    // bare dry run on the world would have answered.
    let cases = |r: &mut RulebornReplay, what: &str| {
        let w = r.w().unwrap().clone();
        let mut answered = 0;
        for ri in 0..w.raiders.len() {
            for (x, y) in [(2, 8), (6, 6), (8, 2)] {
                answered += (super::foreseen(&w, ri as i64, x, y, 300) != super::UNFORESEEN) as usize;
                assert_eq!(r.foresight(ri as i64, x, y, 300), super::UNFORESEEN, "{what}: {ri} to ({x}, {y})");
                let (ax, ay) = aim(x as u8, y as u8);
                assert!(!r.give(ri as i64, Kind::MoveTo as i64, ax, ay), "{what}: the tap is refused too");
            }
        }
        assert!(answered > 0, "{what}: the dry run alone answers");
    };
    // Across a universe, before the landing only Land is taken.
    let (mut r, _, _) = across(7, 3);
    cases(&mut r, "before the crossing");
    // A replay with no room left for one more command.
    let island = Island::example_open();
    let side = island.side() as i16;
    let (lx, ly) = island.landings()[0];
    let mut r = played(island, 7, sim::MAX_TICKS, 3);
    let world = r.world.as_mut().unwrap();
    assert!(world.give(0, Kind::Land, lx as i16 * 256 + 128, ly as i16 * 256 + 128));
    for i in 0..400i16 {
        assert!(world.give((i % 3) as u8, Kind::MoveTo, (i * 3) % side * 256 + 128, (i * 7) % side * 256 + 128));
    }
    step_to(&mut r, 2);
    cases(&mut r, "no room");
    // With room, on one island, the two agree with the bare dry run.
    let r = landed_at(30);
    let w = r.w().unwrap();
    assert_eq!(r.foresight(0, 2, 8, 300), super::foreseen(w, 0, 2, 8, 300));
}

#[test]
fn route_is_the_way_the_order_then_walks() {
    let side = Island::example().side() as u8;
    let mut walked = 0;
    for (x, y) in [(2u8, 8u8), (side - 3, 2), (side / 2, side / 2), (1, side - 2)] {
        for actor in 0..3usize {
            let mut r = landed_at(30);
            let preview = super::route_tiles(r.w().unwrap(), actor as i64, x as i64, y as i64);
            let (ax, ay) = aim(x, y);
            assert!(r.give(actor as i64, Kind::MoveTo as i64, ax, ay));
            assert!(r.step());
            let w = r.w().unwrap();
            let route: Vec<(i32, i32)> =
                w.raiders[actor].route.iter().map(|&t| w.grid.coords(t)).map(|(x, y)| (x as i32, y as i32)).collect();
            assert_eq!(preview, route, "crew {actor} to ({x}, {y})");
            walked += !preview.is_empty() as u32;
        }
    }
    assert!(walked >= 4, "only {walked} routes were not empty");

    let r = landed_at(30);
    let w = r.w().unwrap();
    let at = w.grid.tile_at(w.raiders[0].at.x, w.raiders[0].at.y).unwrap();
    let (x, y) = w.grid.coords(at);
    assert!(super::route_tiles(w, 0, x as i64, y as i64).is_empty(), "its own tile is left out");
    let side = side as i64;
    for (actor, x, y) in [(-1, 2, 8), (3, 2, 8), (0, -1, 8), (0, side, 8), (0, 2, side)] {
        assert!(super::route_tiles(w, actor, x, y).is_empty(), "{actor} to ({x}, {y})");
    }
}

#[test]
fn route_and_foresee_never_spend_a_wall_pass() {
    let mut r = landed_at(30);
    for raider in &mut r.world.as_mut().unwrap().raiders {
        raider.wall_pass = true;
    }
    let side = r.w().unwrap().grid.width as i64;
    for x in 0..side {
        for y in 0..side {
            super::route_tiles(r.w().unwrap(), x % 3, x, y);
            super::foreseen(r.w().unwrap(), y % 3, x, y, 20);
        }
    }
    assert!(r.w().unwrap().raiders.iter().all(|raider| raider.wall_pass), "a preview spent a wall pass");
}

#[test]
fn noise_is_what_the_noise_phase_would_spread() {
    let mut r = landed_at(30);
    let w = r.w().unwrap();
    let side = w.grid.width as i64;
    let (mut reached, mut heard) = (0, 0);
    for t in 0..w.grid.len() {
        let (x, y) = w.grid.coords(t as sim::grid::TileIndex);
        for gait in [0i64, 1, 2] {
            let view = super::noise_view(w, x as i64, y as i64, gait);
            if !w.grid.standable(t as sim::grid::TileIndex) {
                assert_eq!(view, super::NoiseView::default(), "({x}, {y}) is not standable");
                continue;
            }
            let g = sim::Gait::from_command(gait as i16).unwrap();
            let reach = w.sound_reach(t as sim::grid::TileIndex, g.sound());
            let field = sim::noise::field(&w.grid, t as sim::grid::TileIndex, reach);
            assert_eq!(view.reach, reach);
            let tiles: Vec<i32> =
                (0..field.len()).filter(|&i| field[i] != sim::noise::UNHEARD).map(|i| i as i32).collect();
            assert_eq!(view.tiles, tiles);
            let steps: Vec<u8> = tiles.iter().map(|&i| field[i as usize].min(255) as u8).collect();
            assert_eq!(view.steps, steps);
            for (gi, g) in w.guards.iter().enumerate() {
                let on = w.grid.tile_at(g.at.x, g.at.y).is_some_and(|at| field[at as usize] != sim::noise::UNHEARD);
                assert_eq!(view.heard_by.contains(&(gi as i32)), on && g.awake(w.tick), "guard {gi}");
            }
            reached += !view.tiles.is_empty() as u32;
            heard += !view.heard_by.is_empty() as u32;
        }
    }
    assert!(reached > 0 && heard > 0, "reached {reached}, heard {heard}");
    for (x, y, gait) in [(-1, 0, 0), (side, 0, 0), (0, side, 0), (2, 8, 3), (2, 8, -1)] {
        assert_eq!(super::noise_view(w, x, y, gait), super::NoiseView::default(), "({x}, {y}) gait {gait}");
    }

    // Under Wild hunt a run makes no sound at all; a walk still does.
    let w = r.world.as_mut().unwrap();
    w.combos.chords |= 1 << sim::laws_table::Chord::WildHunt as u16;
    let at = w.grid.tile_at(w.raiders[0].at.x, w.raiders[0].at.y).unwrap();
    let (x, y) = w.grid.coords(at);
    assert_eq!(super::noise_view(w, x as i64, y as i64, 2), super::NoiseView::default(), "a silent run");
    assert!(!super::noise_view(w, x as i64, y as i64, 0).tiles.is_empty(), "a walk");
}
