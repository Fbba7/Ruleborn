//! The simulation, inside Godot (§24.7: "written once and compiled for every
//! target it runs on").
//!
//! The client does not draw a recording. It re-simulates the replay with the
//! same crate the server validates with, one tick at a time, and draws the
//! world after each; every second it compares its own checksum with the one
//! the replay carries, so a client that drifted from the server would say so
//! on screen rather than show a different heist (§24.10).

mod island;
#[cfg(test)]
mod tests;

use godot::prelude::*;
use ruleborn_sim as sim;
use sim::fixed::{Ang, Fx, ANG_TURN, FX_ONE};
use sim::island::Island;
use sim::replay::Heist;
use sim::universe::{Crossing, Universe, FAULT_ENTRY};
use sim::World;

struct Ruleborn;

#[gdextension]
unsafe impl ExtensionLibrary for Ruleborn {}

/// One heist, re-simulated a tick at a time.
#[derive(GodotClass)]
#[class(base = RefCounted, init)]
pub struct RulebornReplay {
    heist: Option<Heist>,
    world: Option<World>,
    /// The realm being played or watched; the fixture when none was given.
    island: Option<Island>,
    /// The first second whose checksum disagreed with the replay's, or 0.
    mismatch: i64,
    /// Seconds whose checksums have been compared and agreed.
    agreed: i64,
    /// §18.3's era the next `start` plays in, as the lease named it.
    era: Option<sim::era::Era>,
    /// A heist across a universe (§5.4): the universe and its islands, the
    /// realm a landing now would be in and whether at its fault, and, once
    /// the crew has landed, the crossing. Until then `world` is the realm
    /// on show in the landing picker.
    universe: Option<(Universe, Vec<Island>)>,
    entry: (usize, bool),
    crossing: Option<Crossing>,
}

fn tiles(f: Fx) -> f32 {
    (f.0 as f64 / FX_ONE as f64) as f32
}

fn radians(a: Ang) -> f32 {
    (a.0 as f64 / ANG_TURN as f64 * std::f64::consts::TAU) as f32
}

/// One guard as `guards` hands it to the client, in plain types so a cargo
/// test can read it. Only reads: building one changes nothing in the world,
/// so drawing the guards cannot change the heist or its replay.
#[derive(Clone, Debug, PartialEq)]
struct GuardView {
    /// Where it stands, in tiles.
    at: (f32, f32),
    /// The way it faces, in radians.
    facing: f32,
    /// The cone's whole arc, in radians.
    cone: f32,
    /// How far each of §12.17's three zones reaches, in tiles, before laws,
    /// light and height scale them; `far` is 0 for a role with no far zone.
    near: f32,
    mid: f32,
    far: f32,
    /// The corner of the eye's whole arc, in radians: the same zones at half
    /// the rate.
    peripheral: f32,
    /// The meter, 0 to `sim::ALERTED_AT` (1000).
    suspicion: i32,
    /// §12.17's six states.
    state: sim::guard::State,
    /// Knocked out.
    down: bool,
    /// The tile of the sound it heard this tick, if it heard one.
    heard: Option<(i32, i32)>,
}

fn guard_views(w: &World) -> Vec<GuardView> {
    w.guards.iter().map(|g| GuardView {
        at: (tiles(g.at.x), tiles(g.at.y)),
        facing: radians(g.facing),
        cone: radians(g.cone),
        near: tiles(g.near),
        mid: tiles(g.mid),
        far: tiles(g.far),
        peripheral: radians(g.peripheral),
        suspicion: g.suspicion,
        state: g.state,
        down: g.knocked_out,
        heard: g.heard().map(|t| {
            let (x, y) = w.grid.coords(t);
            (x as i32, y as i32)
        }),
    }).collect()
}

/// One rise of the realm alarm as `alarm_steps` hands it to the client (plan
/// D33, audit L-D4-S31-05), in plain types so a cargo test can read it. Read
/// from what the world already holds, its log, its clock and its guards:
/// building one changes nothing, so drawing the alarm's causes cannot change
/// the heist or its replay.
#[derive(Clone, Debug, PartialEq)]
struct AlarmStepView {
    /// The level reached, 1 to `sim::guard::ALARM_MAX`.
    level: u8,
    /// The tick it was reached.
    tick: u32,
    /// Why: "Clock" (thirty seconds more), "Found" (a knocked-out guard
    /// discovered) or "Bell" (a bell post bumped).
    cause: &'static str,
    /// Where, as a tile: the bell post's, or the found guard's where it lies;
    /// none for the clock, or for a find the world cannot pin to one guard.
    at: Option<(i32, i32)>,
    /// The found guard, when `at` is its tile.
    guard: Option<i32>,
}

/// Every rise of the realm alarm so far, in order. Each `Event::Alarm` is one
/// level; its tick's levels are shared out as `World::step` raised them:
/// one to the clock when thirty seconds have just passed since `alarm_from`,
/// one to each bell whose ring had come (oldest first), the rest to the find
/// when the event says a knocked-out guard was found that tick. A find is
/// placed only while exactly one knocked-out guard has been found.
fn alarm_step_views(w: &World) -> Vec<AlarmStepView> {
    alarm_steps_with(w, w.sheet.ticks(sim::laws_table::Param::EffectDelaySeconds).unwrap_or(0))
}

/// `alarm_step_views` with Delay's ticks given: a bell's ring comes `delay`
/// ticks after its bump. The sheet's Delay now stands for every bell, so a
/// Delay that has come or gone since a bell was bumped can name a bell
/// where it was a find, or the clock where it was a bell.
fn alarm_steps_with(w: &World, delay: u32) -> Vec<AlarmStepView> {
    use sim::events::Event;
    let found: Vec<usize> = (0..w.guards.len()).filter(|&i| w.guards[i].knocked_out && w.guards[i].found).collect();
    let body = (found.len() == 1).then(|| {
        let g = &w.guards[found[0]];
        (w.grid.tile_at(g.at.x, g.at.y).map(|t| coords_of(w, t)), found[0] as i32)
    });
    let mut bells: std::collections::VecDeque<(u32, (i32, i32))> = std::collections::VecDeque::new();
    let mut out: Vec<AlarmStepView> = Vec::new();
    let events = &w.log.events;
    let mut i = 0;
    while i < events.len() {
        let (now, e) = events[i];
        match e {
            Event::Bell { tile, .. } => {
                bells.push_back((now, coords_of(w, tile as sim::grid::TileIndex)));
                i += 1;
            }
            Event::Alarm { found: was_found, .. } => {
                let mut levels = Vec::new();
                // A tick's levels are logged one after another.
                while let Some(&(t, Event::Alarm { level, .. })) = events.get(i) {
                    if t != now {
                        break;
                    }
                    levels.push(level);
                    i += 1;
                }
                let n = levels.len();
                let clock = (now > w.alarm_from && (now - w.alarm_from) % sim::guard::ALARM_STEP_TICKS == 0) as usize;
                let clock = clock.min(n);
                let rest = n - clock;
                let ripe = bells.iter().take_while(|&&(t, _)| t.saturating_add(delay) <= now).count();
                let rung = ripe.min(if was_found { rest.saturating_sub(1) } else { rest });
                let finds = if was_found { rest - rung } else { 0 };
                for (k, &level) in levels.iter().enumerate() {
                    let step = if k < rung {
                        let (_, at) = bells.pop_front().expect("a ripe bell");
                        AlarmStepView { level, tick: now, cause: "Bell", at: Some(at), guard: None }
                    } else if k < rung + finds {
                        match body {
                            Some((Some(at), g)) => AlarmStepView { level, tick: now, cause: "Found", at: Some(at),
                                                                   guard: Some(g) },
                            _ => AlarmStepView { level, tick: now, cause: "Found", at: None, guard: None },
                        }
                    } else {
                        AlarmStepView { level, tick: now, cause: "Clock", at: None, guard: None }
                    };
                    out.push(step);
                }
            }
            _ => i += 1,
        }
    }
    out
}

/// Guard `index`'s sight zones, one byte a tile, by `World::sight_zones`;
/// empty for a negative index. Plain types, so a cargo test can read it.
fn zone_bytes(w: &World, index: i64) -> Vec<u8> {
    if index < 0 {
        return Vec::new();
    }
    w.sight_zones(index as usize)
}

/// The tile at `(x, y)`, in whole tiles, or none off the grid.
fn tile_of(w: &World, x: i64, y: i64) -> Option<sim::grid::TileIndex> {
    let (Ok(x), Ok(y)) = (u16::try_from(x), u16::try_from(y)) else { return None };
    w.grid.index(x, y)
}

fn coords_of(w: &World, t: sim::grid::TileIndex) -> (i32, i32) {
    let (x, y) = w.grid.coords(t);
    (x as i32, y as i32)
}

/// `noise()`'s answer, in plain types (data spec, section 6).
#[derive(Debug, Default, PartialEq, Eq)]
struct NoiseView {
    reach: u16,
    tiles: Vec<i32>,
    steps: Vec<u8>,
    heard_by: Vec<i32>,
}

/// How far a step in `gait` (0 walk, 1 crouch, 2 run) made on tile `(x, y)`
/// carries now, with the noise phase's own rules: Wild hunt's skip first,
/// then `World::sound_reach` and `noise::field`. Nothing for a tile off the
/// grid or not standable, a gait that is none, or a silent run.
fn noise_view(w: &World, x: i64, y: i64, gait: i64) -> NoiseView {
    let Some(t) = tile_of(w, x, y).filter(|&t| w.grid.standable(t)) else { return NoiseView::default() };
    let Some(gait) = i16::try_from(gait).ok().and_then(sim::Gait::from_command) else { return NoiseView::default() };
    if w.silent(gait) {
        return NoiseView::default();
    }
    let reach = w.sound_reach(t, gait.sound());
    let field = sim::noise::field(&w.grid, t, reach);
    let mut view = NoiseView { reach, ..NoiseView::default() };
    for (i, &d) in field.iter().enumerate() {
        if d != sim::noise::UNHEARD {
            view.tiles.push(i as i32);
            view.steps.push(d.min(255) as u8);
        }
    }
    view.heard_by = w.guards.iter().enumerate()
        .filter(|(_, g)| g.awake(w.tick))
        .filter(|(_, g)| w.grid.tile_at(g.at.x, g.at.y).is_some_and(|at| field[at as usize] != sim::noise::UNHEARD))
        .map(|(gi, _)| gi as i32)
        .collect();
    view
}

/// The tiles crew member `actor` would walk if ordered to `(x, y)` now,
/// its own tile left out: `World::route_for`, the route `MoveTo` sets, read
/// without spending a wall pass (data spec, section 7).
fn route_tiles(w: &World, actor: i64, x: i64, y: i64) -> Vec<(i32, i32)> {
    let (Ok(ri), Some(to)) = (usize::try_from(actor), tile_of(w, x, y)) else { return Vec::new() };
    w.route_for(ri, Some(to)).0.into_iter().map(|t| coords_of(w, t)).collect()
}

/// `foresee()`'s cap: 10 seconds of heist.
const FORESEE_TICKS: i64 = 300;

/// `foresee()`'s answer, in plain types: ticks from now, or -1.
#[derive(Debug, PartialEq, Eq)]
struct Foreseen {
    seen_tick: i64,
    seen_at: Option<(i32, i32)>,
    seen_by: i64,
    heard_tick: i64,
    arrives: i64,
}

const UNFORESEEN: Foreseen = Foreseen { seen_tick: -1, seen_at: None, seen_by: -1, heard_tick: -1, arrives: -1 };

/// What happens if crew member `actor` is ordered to `(x, y)` now and the
/// heist runs on with no other order, for up to `ticks` ticks (300 at most):
/// a dry run on a copy of `w`, which is dropped (data spec, section 7). The
/// world is read before the first tick and after each, so 0 is "already":
/// `seen_tick` the first time `World::noticed` answers for a guard, lowest
/// index first; `heard_tick` the first time a guard's `heard()` is the crew
/// member's tile; `arrives` the first time it stands on `(x, y)`. All -1
/// for a crew member or tile that is not there, or an order the clock no
/// longer takes.
fn foreseen(w: &World, actor: i64, x: i64, y: i64, ticks: i64) -> Foreseen {
    let (Ok(ri), Some(to)) = (usize::try_from(actor), tile_of(w, x, y)) else { return UNFORESEEN };
    let (Ok(a), Ok(tx), Ok(ty)) = (u8::try_from(ri), i16::try_from(x * 256 + 128), i16::try_from(y * 256 + 128))
    else {
        return UNFORESEEN;
    };
    if ri >= w.raiders.len() {
        return UNFORESEEN;
    }
    let mut copy = w.clone();
    if !copy.give(a, sim::replay::Kind::MoveTo, tx, ty) {
        return UNFORESEEN;
    }
    let mut out = UNFORESEEN;
    let ticks = ticks.clamp(0, FORESEE_TICKS);
    let mut k = 0;
    loop {
        if out.seen_tick < 0 {
            if let Some((gi, (_, at))) = (0..copy.guards.len()).find_map(|gi| copy.noticed(gi, ri).map(|n| (gi, n))) {
                out.seen_tick = k;
                out.seen_at = Some(coords_of(&copy, at));
                out.seen_by = gi as i64;
            }
        }
        let here = copy.grid.tile_at(copy.raiders[ri].at.x, copy.raiders[ri].at.y);
        if out.heard_tick < 0 && here.is_some() && copy.guards.iter().any(|g| g.heard() == here) {
            out.heard_tick = k;
        }
        if out.arrives < 0 && here == Some(to) {
            out.arrives = k;
        }
        let known = out.seen_tick >= 0 && out.heard_tick >= 0 && out.arrives >= 0;
        if known || k >= ticks || copy.tick >= copy.clock {
            return out;
        }
        copy.step();
        k += 1;
    }
}

/// An island from its bundle bytes, or the fixture realm for none.
fn realm_of(bytes: &PackedByteArray) -> Option<Island> {
    if bytes.is_empty() {
        Some(Island::fixture())
    } else {
        Island::decode(bytes.as_slice()).ok()
    }
}

/// Whether a replay from elsewhere — the server's copy of a heist, which it
/// keeps before it has checked it — is one the simulation would play: the
/// crew and the clock inside what `verified` allows. A crew past eight
/// overflows the out mask, which aborts the app, and a clock of billions of
/// ticks never ends its stepping (the security review's SR-08).
fn playable(heist: &Heist) -> bool {
    (3..=5).contains(&heist.crew)
        && (sim::MIN_TICKS..=sim::MAX_TICKS + sim::era::extra_ticks(heist.era)).contains(&heist.ticks)
}

/// A recorded replay, or none past the limit the server reads (SIM-2): the
/// server refuses a replay over `MAX_HEIST_BYTES` unread.
fn under_limit(bytes: Vec<u8>) -> Vec<u8> {
    if bytes.len() > sim::replay::MAX_HEIST_BYTES { Vec::new() } else { bytes }
}

fn hex(bytes: &[u8]) -> GString {
    let s: String = bytes.iter().map(|b| format!("{b:02x}")).collect();
    GString::from(&s)
}

impl RulebornReplay {
    /// The world on show: the crossing's realm once a heist across a
    /// universe has landed, else the one world.
    fn w(&self) -> Option<&World> {
        self.crossing.as_ref().map(|c| &c.world).or(self.world.as_ref())
    }

    fn w_mut(&mut self) -> Option<&mut World> {
        match self.crossing.as_mut() {
            Some(c) => Some(&mut c.world),
            None => self.world.as_mut(),
        }
    }

    /// The island of the realm on show.
    fn realm(&self) -> Option<&Island> {
        self.crossing.as_ref().map(|c| c.island_now()).or(self.island.as_ref())
    }

    /// One heist's checksum for the second just ended, against the replay's.
    fn compare(&mut self, tick: u32, sum: u64) {
        let Some(heist) = self.heist.as_ref() else { return };
        if tick % sim::TICKS_PER_SECOND == 0 {
            let second = (tick / sim::TICKS_PER_SECOND) as usize;
            match heist.checksums.get(second - 1) {
                Some(&kept) if kept == sim::truncate(sum) => self.agreed += 1,
                Some(_) if self.mismatch == 0 => self.mismatch = second as i64,
                _ => {}
            }
        }
    }

    /// `record`'s bytes, outside Godot's types so a cargo test can read
    /// them; empty when there is nothing to record.
    fn recorded(&self) -> Vec<u8> {
        if let (Some(c), Some((u, islands)), Some(heist)) =
            (self.crossing.as_ref(), self.universe.as_ref(), self.heist.as_ref())
        {
            let Ok(h) = sim::universe::record_universe(u, islands, heist.seed, heist.ticks, heist.crew, heist.era,
                                                       heist.manifest.clone(), c.commands().to_vec())
            else {
                return Vec::new();
            };
            return under_limit(h.encode());
        }
        let (Some(world), Some(heist), Some(realm)) =
            (self.w(), self.heist.as_ref(), self.realm())
        else {
            return Vec::new();
        };
        under_limit(sim::record_with(realm, heist.seed, heist.ticks, heist.crew, heist.era,
                                     heist.manifest.clone(), world.commands().to_vec()).encode())
    }

    /// Whether one more command, given now, leaves the replay inside the
    /// limit the server reads (`MAX_HEIST_BYTES`): the log so far and this
    /// command as the recorder keeps them, with a checksum a second.
    fn room_for(&self, command: sim::replay::Command) -> bool {
        let (Some(heist), Some(world)) = (self.heist.as_ref(), self.w()) else { return false };
        let log = self.crossing.as_ref().map_or(world.commands(), |c| c.commands());
        let commands = log.iter().copied().chain([command]).filter(|c| c.actor < 16).collect();
        let checksums = vec![0; (heist.ticks / sim::TICKS_PER_SECOND) as usize];
        Heist { commands, checksums, ..heist.clone() }.encode().len() <= sim::replay::MAX_HEIST_BYTES
    }

    /// `foresee` behind the replay's own refusals: where `give` would refuse
    /// the move (before the landing across a universe, or with no room left
    /// in the replay), the preview is refused too, so the two cannot differ.
    fn foresight(&self, actor: i64, x: i64, y: i64, ticks: i64) -> Foreseen {
        let Some(w) = self.w() else { return UNFORESEEN };
        if self.universe.is_some() && self.crossing.is_none() {
            return UNFORESEEN;
        }
        let (Ok(a), Some((tx, ty))) = (u8::try_from(actor), x.checked_mul(256).zip(y.checked_mul(256))) else {
            return UNFORESEEN;
        };
        let (Ok(tx), Ok(ty)) = (i16::try_from(tx + 128), i16::try_from(ty + 128)) else { return UNFORESEEN };
        let order = sim::replay::Command { tick: w.tick, actor: a, kind: sim::replay::Kind::MoveTo, x: tx, y: ty };
        if a >= 16 || !self.room_for(order) {
            return UNFORESEEN;
        }
        foreseen(w, actor, x, y, ticks)
    }
}

#[godot_api]
impl RulebornReplay {
    /// The rules version this build computes, which a replay's header must name.
    #[func]
    fn rules_version() -> GString {
        hex(&sim::rules_version())
    }

    /// §11.1's numbers for each role as the simulation plays them, keyed by
    /// the role's name: `{"health", "speed" (tiles a second), "power",
    /// "carry"}`. The Character screen's Stats tab shows these.
    #[func]
    fn role_numbers() -> VarDictionary {
        let mut out = VarDictionary::new();
        for role in [sim::Role::Scout, sim::Role::Warden, sim::Role::Breaker, sim::Role::Carrier, sim::Role::Mender] {
            let mut d = VarDictionary::new();
            d.set("health", role.health() as i64);
            d.set("speed", role.speed_tenths() as f64 / 10.0);
            d.set("power", role.power() as i64);
            d.set("carry", role.carry() as i64);
            out.set(&GString::from(&format!("{role:?}")), &d);
        }
        out
    }

    /// Load a replay onto the realm it was played in. With no island, the
    /// fixture realm the golden replays are recorded on. False if either does
    /// not decode, the replay is not one the simulation plays (`playable`),
    /// or the realm is not the one the replay names: with no island too, so a
    /// heist played elsewhere is never shown on the fixture realm (RB-43).
    #[func]
    fn load(&mut self, replay: PackedByteArray, island: PackedByteArray) -> bool {
        let Some(heist) = Heist::decode(replay.as_slice()) else { return false };
        if !playable(&heist) {
            return false;
        }
        let Some(realm) = realm_of(&island) else { return false };
        if realm.digest() != heist.island {
            return false;
        }
        self.world = Some(World::from_island(&realm, &heist));
        self.island = Some(realm);
        self.heist = Some(heist);
        self.universe = None;
        self.crossing = None;
        self.mismatch = 0;
        self.agreed = 0;
        true
    }

    /// The era the next heist is played in (§18.3), by its content id as a
    /// lease names it; empty for none. False for an id that is not an era.
    #[func]
    fn set_era(&mut self, id: GString) -> bool {
        let id = id.to_string();
        if id.is_empty() {
            self.era = None;
            return true;
        }
        match sim::era::Era::from_id(&id) {
            Some(era) => {
                self.era = Some(era);
                true
            }
            None => false,
        }
    }

    /// Start a heist to be played rather than watched: on `island` (a
    /// bundle, as a lease names it; empty for the fixture realm), with this
    /// seed, clock and crew, and no commands yet. Taps become commands
    /// through `give`, and `record` writes the replay the server checks.
    #[func]
    ///
    /// The seed is decimal text: a lease's seed is an unsigned 64-bit number,
    /// and GDScript's integers are signed, so half of all seeds would not
    /// survive the trip as one.
    fn start(&mut self, seed: GString, ticks: i64, crew: i64, island: PackedByteArray) -> bool {
        self.start_planned(seed, ticks, crew, PackedByteArray::new(), island)
    }

    /// `start`, with the planner's crew (§12.5): `manifest` is the replay's
    /// own wire form of it — each member's kind, form, level and traits, the
    /// Sage and the casts — which the replay then carries (`RBH3`) and the
    /// server checks against the roster. Empty plays the crew by role. False
    /// if it does not read for `crew` members.
    #[func]
    fn start_planned(&mut self, seed: GString, ticks: i64, crew: i64, manifest: PackedByteArray,
                     island: PackedByteArray) -> bool {
        if !(3..=5).contains(&crew) || ticks <= 0 {
            return false;
        }
        // CLI-23: a clock past u32 is refused, not wrapped onto another.
        let Ok(ticks) = u32::try_from(ticks) else { return false };
        let manifest = if manifest.is_empty() {
            None
        } else {
            let mut at = 0usize;
            match sim::replay::Manifest::read(manifest.as_slice(), &mut at, crew as u8) {
                Some(m) if at == manifest.len() => Some(m),
                _ => return false,
            }
        };
        let Ok(seed) = seed.to_string().parse::<u64>() else { return false };
        let Some(realm) = realm_of(&island) else { return false };
        let heist = Heist {
            seed,
            island: realm.digest(),
            rules: sim::rules_version(),
            ticks,
            crew: crew as u8,
            era: self.era,
            // §12.5: the planner's crew, or by role when there is none.
            manifest,
            commands: Vec::new(),
            checksums: Vec::new(),
        };
        self.world = Some(World::from_island(&realm, &heist));
        self.heist = Some(heist);
        self.island = Some(realm);
        self.universe = None;
        self.crossing = None;
        self.mismatch = 0;
        self.agreed = 0;
        true
    }

    /// Start a heist across a universe (§5.4): `universe` its `RBU1` bundle
    /// and `islands` its realms' islands in its order, as the lease names
    /// them, with this seed and crew and the planner's manifest (empty for
    /// none). Nothing is landed yet: `preview` shows a realm for the landing
    /// picker, and the landing (`give` of Land at tick 0) lands there. False
    /// if anything does not decode or the islands are not the universe's.
    #[func]
    fn start_universe(&mut self, seed: GString, crew: i64, manifest: PackedByteArray, universe: PackedByteArray,
                      islands: Array<PackedByteArray>) -> bool {
        let Some(u) = Universe::decode(universe.as_slice()) else { return false };
        let realms: Vec<Island> = islands.iter_shared().filter_map(|b| Island::decode(b.as_slice()).ok()).collect();
        if realms.len() != u.realms.len() || realms.iter().zip(&u.realms).any(|(i, r)| i.digest() != r.1) {
            return false;
        }
        // The heist header, on the Heart's clock until a realm is previewed.
        if !self.start_planned(seed, sim::universe::clock_ticks(0) as i64, crew, manifest,
                               PackedByteArray::from(realms[0].encode().as_slice())) {
            return false;
        }
        if let Some(h) = self.heist.as_mut() {
            h.island = u.digest();
        }
        self.universe = Some((u, realms));
        self.entry = (0, false);
        true
    }

    /// The universe's realms, in its order: each its code (0 the Heart, k
    /// outer realm k), the links on its shortest route to the Heart (-1 for
    /// none), whether a fault opens from it, and its island's side. Empty
    /// for a heist of one island.
    #[func]
    fn universe_realms(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some((u, islands)) = self.universe.as_ref() else { return out };
        for (place, (code, _)) in u.realms.iter().enumerate() {
            let mut d = VarDictionary::new();
            d.set("code", *code as i64);
            d.set("links", u.route(place).map_or(-1, |r| r.len() as i64 - 1));
            d.set("fault", u.faults.contains(&(place as u8)));
            d.set("side", islands[place].side() as i64);
            out.push(&d);
        }
        out
    }

    /// The landing picker's realm on show: `place`'s island to land on its
    /// edge, or — with `fault` — the Heart, which an entry at `place`'s fault
    /// comes straight into; on a clock of `ticks`, the lease's for that
    /// realm. False before the crew has landed only if there is no such
    /// realm; always false once it has.
    #[func]
    fn preview(&mut self, place: i64, fault: bool, ticks: i64) -> bool {
        if self.crossing.is_some() || ticks <= 0 {
            return false;
        }
        let Some((u, islands)) = self.universe.as_ref() else { return false };
        let place = place as usize;
        if place == 0 || place >= islands.len() || (fault && !u.faults.contains(&(place as u8))) {
            return false;
        }
        let shown = islands[if fault { 0 } else { place }].clone();
        let Ok(ticks) = u32::try_from(ticks) else { return false };
        let Some(heist) = self.heist.as_mut() else { return false };
        heist.ticks = ticks;
        self.world = Some(World::from_island(&shown, heist));
        self.island = Some(shown);
        self.entry = (place, fault);
        true
    }

    /// The realm the crew is in, by its code (0 the Heart, k outer realm
    /// k), and the realms still on its route to the Heart after it; -1 and
    /// 0 for a heist of one island or before the crew has landed.
    #[func]
    fn realm_code(&self) -> i64 {
        match (self.crossing.as_ref(), self.universe.as_ref()) {
            (Some(c), Some((u, _))) => u.realms[c.realm_now()].0 as i64,
            _ => -1,
        }
    }

    #[func]
    fn realms_to_go(&self) -> i64 {
        self.crossing.as_ref().map_or(0, |c| (c.route.len() - 1 - c.leg) as i64)
    }

    /// The realms the crew has been through, by code, in the route's order.
    #[func]
    fn realms_crossed(&self) -> PackedInt32Array {
        match (self.crossing.as_ref(), self.universe.as_ref()) {
            (Some(c), Some((u, _))) => c.route[..=c.leg].iter().map(|&p| u.realms[p].0 as i32).collect(),
            _ => PackedInt32Array::new(),
        }
    }

    /// A command, now: `kind` is replay.rs's Kind (0 MoveTo, 1 Gait, 2 Halt,
    /// 3 Crack, 4 Load, 5 Skiff, 6 Attack, 7 Break, 8 Drop, 9 Disarm, 10
    /// Drag, 11 Land), `x` and `y` a tile position at 1/256 of a tile or the
    /// kind's own argument. False if there is no such kind or the clock has
    /// run out. A landing counts only at tick 0 (§5.4). False too for an
    /// actor the replay cannot carry, a position that is no i16 (CLI-23),
    /// and a command the replay has no room left for (SIM-2): the device
    /// stops taking commands before the replay would pass the limit.
    #[func]
    fn give(&mut self, actor: i64, kind: i64, x: i64, y: i64) -> bool {
        let Some(kind) = u8::try_from(kind).ok().and_then(sim::replay::Kind::from_u8) else { return false };
        let (Ok(x), Ok(y)) = (i16::try_from(x), i16::try_from(y)) else { return false };
        // Across a universe, the landing makes the crossing: in the realm
        // previewed, or at its fault, the Land command's nibble naming it.
        if let (Some((u, islands)), None) = (self.universe.as_ref(), self.crossing.as_ref()) {
            let Some(heist) = self.heist.as_ref() else { return false };
            if kind != sim::replay::Kind::Land {
                return false;
            }
            let (place, fault) = self.entry;
            let actor = place as u8 | if fault { FAULT_ENTRY } else { 0 };
            let land = sim::replay::Command { tick: 0, actor, kind, x, y };
            let header = Heist { commands: vec![land], ..heist.clone() };
            return match Crossing::new(u, islands, &header) {
                Ok(c) => {
                    self.crossing = Some(c);
                    true
                }
                Err(_) => false,
            };
        }
        // The replay packs the actor in four bits (RB-55).
        let Some(actor) = u8::try_from(actor).ok().filter(|&a| a < 16) else { return false };
        let Some(tick) = self.w().map(|w| w.tick) else { return false };
        if !self.room_for(sim::replay::Command { tick, actor, kind, x, y }) {
            return false;
        }
        if let Some(c) = self.crossing.as_mut() {
            return c.give(actor, kind, x, y);
        }
        let Some(world) = self.w_mut() else { return false };
        world.give(actor, kind, x, y)
    }

    /// A rehearsal (§13): the crew of `style` (1 cautious, 2 greedy, 3
    /// fast) against `island` (empty for the fixture realm) with this seed,
    /// clock and crew, as the simulation's own policy plays it. The replay's
    /// bytes, for `load`; empty if the island or style does not read.
    #[func]
    fn rehearse(island: PackedByteArray, style: i64, seed: GString, ticks: i64, crew: i64) -> PackedByteArray {
        let (Some(realm), Some(style), Ok(seed)) = (realm_of(&island),
            sim::reference::Style::from_u8(style.clamp(0, 255) as u8), seed.to_string().parse::<u64>())
        else {
            return PackedByteArray::new();
        };
        let heist = sim::reference::rehearse(&realm, seed, ticks.clamp(1, 18_000) as u32, crew.clamp(3, 5) as u8,
                                             style);
        PackedByteArray::from(heist.encode().as_slice())
    }

    /// The heist as played so far, written down as the replay a device queues
    /// (§24.12): the header, the command log and a checksum a second, made by
    /// re-simulating the log from the start.
    #[func]
    fn record(&self) -> PackedByteArray {
        PackedByteArray::from(self.recorded().as_slice())
    }

    /// What the server does with a replay (§24.12's Validate), on `island`
    /// (empty for the fixture realm): `{"ok": true, "grade": …}` or
    /// `{"ok": false, "refused": …}`.
    #[func]
    fn validate(replay: PackedByteArray, island: PackedByteArray) -> VarDictionary {
        let mut d = VarDictionary::new();
        let (Some(heist), Some(realm)) = (Heist::decode(replay.as_slice()), realm_of(&island)) else {
            d.set("ok", false);
            d.set("refused", &GString::from("malformed"));
            return d;
        };
        match sim::verify_on(&realm, &heist) {
            Ok(o) => {
                d.set("ok", true);
                d.set("grade", &GString::from(&format!("{:?}", o.grade)));
                d.set("banked", o.banked);
            }
            Err(r) => {
                d.set("ok", false);
                d.set("refused", &GString::from(&format!("{r:?}")));
            }
        }
        d
    }

    /// One tick. False once the heist's clock has run out, and across a
    /// universe before the crew has landed.
    #[func]
    fn step(&mut self) -> bool {
        let Some(ticks) = self.heist.as_ref().map(|h| h.ticks) else { return false };
        if self.universe.is_some() {
            let Some(c) = self.crossing.as_mut() else { return false };
            if c.world.tick >= ticks {
                return false;
            }
            let sum = c.step();
            let tick = c.world.tick;
            self.compare(tick, sum);
            return true;
        }
        let Some(world) = self.world.as_mut() else { return false };
        if world.tick >= ticks {
            return false;
        }
        let sum = world.step();
        let tick = world.tick;
        self.compare(tick, sum);
        true
    }

    /// `validate` for a heist across a universe: its bundle and islands as
    /// `start_universe` takes them.
    #[func]
    fn validate_universe(replay: PackedByteArray, universe: PackedByteArray,
                         islands: Array<PackedByteArray>) -> VarDictionary {
        let mut d = VarDictionary::new();
        let realms: Vec<Island> = islands.iter_shared().filter_map(|b| Island::decode(b.as_slice()).ok()).collect();
        let (Some(heist), Some(u)) = (Heist::decode(replay.as_slice()), Universe::decode(universe.as_slice())) else {
            d.set("ok", false);
            d.set("refused", &GString::from("malformed"));
            return d;
        };
        match sim::universe::verify_universe(&u, &realms, &heist) {
            Ok(o) => {
                d.set("ok", true);
                d.set("grade", &GString::from(&format!("{:?}", o.grade)));
                d.set("banked", o.banked);
            }
            Err(r) => {
                d.set("ok", false);
                d.set("refused", &GString::from(&format!("{r:?}")));
            }
        }
        d
    }

    /// The rules version the loaded replay's header names.
    #[func]
    fn rules(&self) -> GString {
        self.heist.as_ref().map_or(GString::new(), |h| hex(&h.rules))
    }

    /// The command log so far, one dictionary a command: tick, actor, kind
    /// (replay.rs's number), x, y.
    #[func]
    fn commands(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let log = match (self.crossing.as_ref(), self.w()) {
            (Some(c), _) => c.commands(),
            (None, Some(w)) => w.commands(),
            _ => return out,
        };
        for c in log {
            let mut d = VarDictionary::new();
            d.set("tick", c.tick as i64);
            d.set("actor", c.actor as i64);
            d.set("kind", c.kind as u8 as i64);
            d.set("x", c.x as i64);
            d.set("y", c.y as i64);
            out.push(&d);
        }
        out
    }

    /// The loaded or started heist's seed, as decimal text (see `start`), and
    /// its crew size.
    #[func]
    fn seed(&self) -> GString {
        self.heist.as_ref().map_or(GString::new(), |h| GString::from(&h.seed.to_string()))
    }

    #[func]
    fn crew_size(&self) -> i64 {
        self.heist.as_ref().map_or(0, |h| h.crew as i64)
    }

    #[func]
    fn tick(&self) -> i64 {
        self.w().map_or(0, |w| w.tick as i64)
    }

    #[func]
    fn ticks(&self) -> i64 {
        self.heist.as_ref().map_or(0, |h| h.ticks as i64)
    }

    #[func]
    fn ticks_per_second() -> i64 {
        sim::TICKS_PER_SECOND as i64
    }

    /// The first second the re-simulation and the replay disagree, or 0.
    #[func]
    fn mismatch(&self) -> i64 {
        self.mismatch
    }

    #[func]
    fn seconds_agreed(&self) -> i64 {
        self.agreed
    }

    #[func]
    fn size(&self) -> Vector2i {
        self.w().map_or(Vector2i::ZERO, |w| {
            Vector2i::new(w.grid.width as i32, w.grid.height as i32)
        })
    }

    /// Each tile, row by row: 0 for open ground, 1 + the feature's code
    /// otherwise, in `sim::grid::Feature`'s order.
    #[func]
    fn features(&self) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        (0..w.grid.len())
            .map(|i| w.grid.feature(i as _).map_or(0, |f| f as u8 + 1))
            .collect()
    }

    /// The way each tile's directional feature faces, row by row: 0 north,
    /// 1 east, 2 south, 3 west, and 255 where nothing faces (G56).
    #[func]
    fn facings(&self) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        (0..w.grid.len())
            .map(|i| match w.grid.feature(i as _) {
                Some(f) if f.directional() => w.grid.facing(i as _),
                _ => 255,
            })
            .collect()
    }

    /// The tiles a Glass golem's crystal wall stands on this tick (§11.11).
    #[func]
    fn walls(&self) -> Array<Vector2i> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for i in 0..w.grid.len() {
            if w.grid.is_raised(i as _) {
                let (x, y) = w.grid.coords(i as _);
                out.push(Vector2i::new(x as i32, y as i32));
            }
        }
        out
    }

    /// §6.2's tunnels, each its two mouths as tiles, the lower first.
    #[func]
    fn tunnels(&self) -> Array<Vector2i> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for i in 0..w.grid.len() {
            if let Some(far) = w.grid.tunnel_exit(i as _).filter(|&f| f as usize > i) {
                let ((ax, ay), (bx, by)) = (w.grid.coords(i as _), w.grid.coords(far));
                out.push(Vector2i::new(ax as i32, ay as i32));
                out.push(Vector2i::new(bx as i32, by as i32));
            }
        }
        out
    }

    /// Each tile's surface, row by row: 0 plain, 1 gravel, 2 water, 3 moss,
    /// in `sim::grid::Surface`'s order.
    #[func]
    fn surfaces(&self) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        (0..w.grid.len()).map(|i| w.grid.surface(i as _) as u8).collect()
    }

    /// Each tile's height in levels, row by row.
    #[func]
    fn heights(&self) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        (0..w.grid.len()).map(|i| w.grid.height(i as _)).collect()
    }

    /// §5.4's landing spots on the heist's island: every open edge tile, in
    /// row order. What a landing picker offers.
    #[func]
    fn landings(&self) -> Array<Vector2i> {
        let mut out = Array::new();
        let Some(realm) = self.realm() else { return out };
        for (x, y) in realm.landings() {
            out.push(Vector2i::new(x as i32, y as i32));
        }
        out
    }

    /// §5.4's landing picker: each open edge tile with whether a landing
    /// there goes unheard, read from the terrain alone (`landing_covered`),
    /// so the mark is the same whatever guards and wards the island places.
    #[func]
    fn landing_marks(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(realm) = self.realm() else { return out };
        for (x, y) in realm.landings() {
            let mut d = VarDictionary::new();
            d.set("at", Vector2i::new(x as i32, y as i32));
            d.set("covered", realm.landing_covered(x, y));
            out.push(&d);
        }
        out
    }

    /// §5.4: how many walked tiles a landing is heard across, a law's noise
    /// radius stretching the six (`World::landing_reach`).
    #[func]
    fn landing_reach(&self) -> i64 {
        self.w().map_or(sim::heist::LANDING_HEARD_TILES as i64, |w| w.landing_reach() as i64)
    }

    /// The landings from which the crew can walk to the Vault: what a
    /// default landing chooses from (`Island::reaching`).
    #[func]
    fn reaching(&self) -> Array<Vector2i> {
        let mut out = Array::new();
        let Some(realm) = self.realm() else { return out };
        for (x, y) in realm.reaching() {
            out.push(Vector2i::new(x as i32, y as i32));
        }
        out
    }

    /// Whether the crew is on the island yet: it has landed, or the heist
    /// is past its first tick. Before that the crew stands nowhere a raider
    /// would meet it, so nothing should draw it.
    #[func]
    fn has_landed(&self) -> bool {
        self.w().is_some_and(|w| w.landing.is_some() || w.tick > 0)
    }

    #[func]
    fn crew(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for r in &w.raiders {
            let mut d = VarDictionary::new();
            d.set("at", Vector2::new(tiles(r.at.x), tiles(r.at.y)));
            d.set("role", &GString::from(&format!("{:?}", r.role)));
            d.set("carried", r.carried);
            d.set("carry", r.role.carry());
            d.set("health", r.health);
            d.set("standing", &GString::from(&format!("{:?}", r.standing)));
            d.set("gait", &GString::from(&format!("{:?}", r.gait)));
            // §21.8's portrait: its kind (§12.5's manifest) and ability uses left.
            let kind = r.kind.and_then(|k| sim::ruleborn::RULEBORN.get(k as usize)).map_or("", |k| k.id);
            d.set("kind", &GString::from(kind));
            d.set("uses", r.uses as i64);
            d.set("ready", r.ready);
            out.push(&d);
        }
        out
    }

    /// Every guard as the client draws it; `GuardView` says what each
    /// field is (docs/art/3d-quality/data-spec.md, "Guards").
    #[func]
    fn guards(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for g in guard_views(w) {
            let mut d = VarDictionary::new();
            d.set("at", Vector2::new(g.at.0, g.at.1));
            d.set("facing", g.facing);
            d.set("cone", g.cone);
            d.set("near", g.near);
            d.set("mid", g.mid);
            d.set("far", g.far);
            d.set("peripheral", g.peripheral);
            d.set("suspicion", g.suspicion as i64);
            d.set("state", &GString::from(&format!("{:?}", g.state)));
            d.set("down", g.down);
            if let Some((x, y)) = g.heard {
                d.set("heard", Vector2i::new(x, y));
            }
            out.push(&d);
        }
        out
    }

    /// §10.3's wards on the island: kind, tile, and whether it still acts.
    #[func]
    fn wards(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for ward in &w.wards {
            let mut d = VarDictionary::new();
            let (x, y) = w.grid.centre(ward.tile);
            d.set("at", Vector2::new(tiles(x), tiles(y)));
            d.set("kind", &GString::from(&format!("{:?}", ward.kind)));
            // Its level, which the kit draws (§21.5: a level-2 ward's gold inlay).
            d.set("level", ward.level as i64);
            d.set("live", ward.live());
            out.push(&d);
        }
        out
    }

    /// Each woven law's pylon: where it stands, whether it is still up (§7.1:
    /// breaking the pylon ends the law), its law's id and its school.
    #[func]
    fn pylons(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for law in &w.laws {
            let mut d = VarDictionary::new();
            let (x, y) = w.grid.centre(law.pylon);
            d.set("at", Vector2::new(tiles(x), tiles(y)));
            d.set("standing", law.broken_at.is_none());
            // The law woven in it and its school (§21.5: a pylon is crowned
            // with its school's shape).
            let def = &sim::laws_table::LAWS[law.def];
            d.set("law", &GString::from(def.id));
            d.set("school", &GString::from(&def.school.to_lowercase()));
            out.push(&d);
        }
        out
    }

    /// The Sage on the heist (§11.7): its id, each power's name and uses left,
    /// and the tick its cooldown ends; empty without one.
    #[func]
    fn sage(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        let Some(s) = self.w().and_then(|w| w.sage) else { return d };
        let def = &sim::ruleborn::SAGES[s.sage as usize];
        d.set("id", &GString::from(def.id));
        let mut powers = Array::<VarDictionary>::new();
        for (i, (power, _)) in def.powers.iter().enumerate() {
            let mut p = VarDictionary::new();
            p.set("power", &GString::from(&format!("{power:?}")));
            p.set("uses", s.uses[i] as i64);
            powers.push(&p);
        }
        d.set("powers", &powers);
        d.set("cooling_until", s.cooling_until as i64);
        d
    }

    /// The casts the manifest carries (§12.5), by law id, and whether each
    /// has been used.
    #[func]
    fn casts(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for (i, row) in w.casts.iter().enumerate() {
            let mut d = VarDictionary::new();
            let law = sim::laws_table::LAWS.get(*row as usize).map_or("", |l| l.id);
            d.set("law", &GString::from(law));
            d.set("used", w.casts_used & (1 << i) != 0);
            out.push(&d);
        }
        out
    }

    /// The Vault's tile, its health and what is left to load.
    #[func]
    fn vault(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        if let Some(w) = self.w() {
            let (x, y) = w.grid.centre(w.vault.tile);
            d.set("at", Vector2::new(tiles(x), tiles(y)));
            d.set("health", w.vault.health);
            d.set("exposed", w.vault.exposed);
            d.set("open", w.vault.opened_at.is_some());
        }
        d
    }

    /// The tiles guard `index`'s cone reaches, by `World::seen_tiles` — the
    /// simulation's own sight rule, so what is drawn is what is decided.
    #[func]
    fn seen(&self, index: i64) -> PackedInt32Array {
        let Some(w) = self.w() else { return PackedInt32Array::new() };
        if index < 0 {
            return PackedInt32Array::new();
        }
        w.seen_tiles(index as usize).into_iter().map(|t| t as i32).collect()
    }

    /// Guard `index`'s three zones on the ground, one byte a tile, row by
    /// row: bits 0 and 1 the zone (0 unseen, 1 near, 2 mid, 3 far), bit 2 the
    /// corner of the eye only. `World::sight_zones`, the tests `noticed` runs;
    /// empty for a sleeping or stunned guard or an index out of range
    /// (docs/art/3d-quality/data-spec.md, section 5).
    #[func]
    fn zones(&self, index: i64) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        PackedByteArray::from(zone_bytes(w, index).as_slice())
    }

    /// Each tile's light and hides this tick, one byte of flags a tile, row
    /// by row: bit 0 unlit, bit 1 lantern-lit, bit 2 tall grass or a bush,
    /// bit 3 a feature that hides anyone beyond some tiles, bit 4 a still
    /// crew member standing there now is hidden (the bush counts the crew in
    /// it). `World::cover_tiles` (docs/art/3d-quality/data-spec.md, section 5).
    #[func]
    fn cover(&self) -> PackedByteArray {
        let Some(w) = self.w() else { return PackedByteArray::new() };
        PackedByteArray::from(w.cover_tiles().as_slice())
    }

    /// How far a step in `gait` (0 walk, 1 crouch, 2 run) made now on tile
    /// `(x, y)`, in whole tiles, carries: `{"reach"` steps, `"tiles"` the
    /// tile indices it reaches, `"steps"` the steps to each (255 at most),
    /// `"heard_by"` the awake guards standing on one of them`}`. The noise
    /// phase's own rules (`World::sound_reach`); a silent run under Wild hunt
    /// reaches nothing (docs/art/3d-quality/data-spec.md, section 6).
    #[func]
    fn noise(&self, x: i64, y: i64, gait: i64) -> VarDictionary {
        let view = self.w().map_or_else(NoiseView::default, |w| noise_view(w, x, y, gait));
        let mut d = VarDictionary::new();
        d.set("reach", view.reach as i64);
        d.set("tiles", &PackedInt32Array::from(view.tiles.as_slice()));
        d.set("steps", &PackedByteArray::from(view.steps.as_slice()));
        d.set("heard_by", &PackedInt32Array::from(view.heard_by.as_slice()));
        d
    }

    /// The tiles crew member `actor` would walk to `(x, y)`, in whole tiles,
    /// if ordered now, its own tile left out: the route `MoveTo` sets
    /// (`World::route_for`), read without spending a wall pass. Empty when
    /// there is no way, or for a crew member or tile that is not there
    /// (docs/art/3d-quality/data-spec.md, section 7).
    #[func]
    fn route(&self, actor: i64, x: i64, y: i64) -> Array<Vector2i> {
        let Some(w) = self.w() else { return Array::new() };
        route_tiles(w, actor, x, y).into_iter().map(|(x, y)| Vector2i::new(x, y)).collect()
    }

    /// A dry run of ordering crew member `actor` to `(x, y)`, in whole tiles,
    /// now, for up to `ticks` ticks (300 at most), on a copy of the world:
    /// `{"seen_tick"`, `"seen_at"` and `"seen_by"` (only when seen),
    /// `"heard_tick"`, `"arrives"}`, in ticks from now, -1 for never. The
    /// heist, its command log and its replay are not touched
    /// (docs/art/3d-quality/data-spec.md, section 7).
    #[func]
    fn foresee(&self, actor: i64, x: i64, y: i64, ticks: i64) -> VarDictionary {
        let f = self.foresight(actor, x, y, ticks);
        let mut d = VarDictionary::new();
        d.set("seen_tick", f.seen_tick);
        if let Some((sx, sy)) = f.seen_at {
            d.set("seen_at", Vector2i::new(sx, sy));
            d.set("seen_by", f.seen_by);
        }
        d.set("heard_tick", f.heard_tick);
        d.set("arrives", f.arrives);
        d
    }

    #[func]
    fn alarm(&self) -> i64 {
        self.w().map_or(0, |w| w.alarm as i64)
    }

    /// Every rise of the realm alarm so far, oldest first (plan D33):
    /// `[{"level", "tick", "cause": "Clock" | "Found" | "Bell", "at": Vector2i
    /// (the bell post's or the found guard's tile, when known), "guard" (the
    /// found guard, when known)}]`; empty with nothing loaded. Only reads.
    #[func]
    fn alarm_steps(&self) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(w) = self.w() else { return out };
        for s in alarm_step_views(w) {
            let mut d = VarDictionary::new();
            d.set("level", s.level as i64);
            d.set("tick", s.tick as i64);
            d.set("cause", &GString::from(s.cause));
            if let Some((x, y)) = s.at {
                d.set("at", Vector2i::new(x, y));
            }
            if let Some(g) = s.guard {
                d.set("guard", g as i64);
            }
            out.push(&d);
        }
        out
    }

    /// §13.2's report of the heist played so far on one island (TD.39), in
    /// the server's shape: `{"held"` seconds, `"alarm"`, `"bells"`, `"seen"`
    /// [{crew, x, y}], `"fired"` [{ward, x, y, times}], `"caught_by"` [{row,
    /// x, y}]}`; empty across a universe or with nothing loaded.
    #[func]
    fn report(&self) -> VarDictionary {
        const WARDS: [&str; 6] = ["crystal_wall", "thorn_hedge", "static_coil", "gravity_well", "time_snare",
                                  "lantern_glare"];
        let mut d = VarDictionary::new();
        let (None, Some(w), Some(realm)) = (self.crossing.as_ref(), self.w(), self.island.as_ref()) else { return d };
        let r = w.report(realm);
        d.set("held", r.held as i64);
        d.set("alarm", r.alarm as i64);
        d.set("bells", r.bells as i64);
        let place = |x: u8, y: u8| {
            let mut e = VarDictionary::new();
            e.set("x", x as i64);
            e.set("y", y as i64);
            e
        };
        let mut seen: Array<VarDictionary> = Array::new();
        for &(c, x, y) in &r.seen {
            let mut e = place(x, y);
            e.set("crew", c as i64);
            seen.push(&e);
        }
        d.set("seen", &seen);
        let mut fired: Array<VarDictionary> = Array::new();
        for &(k, x, y, n) in &r.fired {
            let mut e = place(x, y);
            e.set("ward", WARDS.get(k as usize).copied().unwrap_or(""));
            e.set("times", n as i64);
            fired.push(&e);
        }
        d.set("fired", &fired);
        let mut caught: Array<VarDictionary> = Array::new();
        for &(row, x, y) in &r.caught_by {
            let mut e = place(x, y);
            if row != 255 {
                e.set("row", row as i64);
            }
            caught.push(&e);
        }
        d.set("caught_by", &caught);
        d
    }

    /// What the heist came to (§12.9), as the re-simulation reads it: across
    /// a universe, every realm's.
    #[func]
    fn outcome(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        let o = match (self.crossing.as_ref(), self.w()) {
            (Some(c), _) => Some(c.outcome()),
            (None, Some(w)) => Some(w.outcome()),
            _ => None,
        };
        if let Some(o) = o {
            d.set("grade", &GString::from(&format!("{:?}", o.grade)));
            d.set("banked", o.banked);
            d.set("capacity", o.capacity);
            d.set("caught", o.caught as i64);
            d.set("out", o.out as i64);
        }
        d
    }
}

/// §5.5's stability, priced by the simulation's one function (TD.14), the
/// same the server charges with: a weave's price on screen is the price
/// paid.
#[derive(GodotClass)]
#[class(base = RefCounted, init)]
pub struct RulebornStability {}

#[godot_api]
impl RulebornStability {
    /// The universe in `sim::stability::decode`'s wire form, priced:
    /// `{"ok", "band", "capacity", "draw", "total", "strain", "chords":
    /// [{"realm", "chord"}], "lines": [{"cost", "micro", "harmonies",
    /// "resonances", "chords", "dissonances", "harmony_notes",
    /// "dissonance_notes"}]}`, or `{"ok": false}` if it does not read. Amounts
    /// are points for showing, and each line's `micro` the simulation's
    /// exact millionths.
    #[func]
    fn price(wire: PackedByteArray) -> VarDictionary {
        let mut d = VarDictionary::new();
        let Some((laws, schools, capacity, era)) = sim::stability::decode(wire.as_slice()) else {
            d.set("ok", false);
            return d;
        };
        let p = sim::stability::price(&laws, &schools, capacity, era);
        let points = |v: u64| v as f64 / sim::stability::POINT as f64;
        d.set("ok", true);
        d.set("band", p.band as i64);
        d.set("capacity", points(p.capacity));
        d.set("draw", points(p.draw));
        d.set("total", points(p.total));
        d.set("total_micro", p.total as i64);
        d.set("strain", points(p.strain));
        let mut chords: Array<VarDictionary> = Array::new();
        for (realm, c) in &p.chords {
            let mut cd = VarDictionary::new();
            cd.set("realm", *realm as i64);
            let row = sim::laws_table::CHORDS.iter().position(|(k, _)| k == c).unwrap_or(0);
            cd.set("chord", &GString::from(sim::laws_table::CHORD_IDS[row]));
            chords.push(&cd);
        }
        d.set("chords", &chords);
        let mut lines: Array<VarDictionary> = Array::new();
        for l in &p.lines {
            let mut ld = VarDictionary::new();
            ld.set("cost", points(l.cost));
            ld.set("micro", l.cost as i64);
            ld.set("harmonies", l.harmonies as i64);
            ld.set("resonances", l.resonances as i64);
            ld.set("chords", l.chords as i64);
            ld.set("dissonances", l.dissonances as i64);
            ld.set("harmony_notes", l.harmony_notes as i64);
            ld.set("dissonance_notes", l.dissonance_notes as i64);
            lines.push(&ld);
        }
        d.set("lines", &lines);
        d
    }

    /// The simulation's laws, in the rows the wire names them by.
    #[func]
    fn law_ids() -> PackedStringArray {
        sim::laws_table::LAWS.iter().map(|l| GString::from(l.id)).collect()
    }
}

#[cfg(test)]
mod guard_view_tests {
    //! `guards`' fields (3D0-DT1-data-spec): reading them every tick leaves
    //! the heist, and so the replay, byte for byte what it was.
    use super::{guard_views, zone_bytes, RulebornReplay};
    use ruleborn_sim as sim;
    use sim::guard::State;
    use sim::island::Island;
    use sim::replay::{Heist, Kind};
    use sim::World;

    fn played(island: &Island, seed: u64, ticks: u32, crew: u8) -> RulebornReplay {
        let heist = Heist { seed, island: island.digest(), rules: sim::rules_version(), ticks, crew, era: None,
                            manifest: None, commands: Vec::new(), checksums: Vec::new() };
        RulebornReplay { world: Some(World::from_island(island, &heist)), heist: Some(heist),
                         island: Some(island.clone()), mismatch: 0, agreed: 0, era: None, universe: None,
                         entry: (0, false), crossing: None }
    }

    /// The heist both runs play: the crew lands at the north-west corner
    /// of the example realm and, at one second, one of them walks down the
    /// west side into the south guard's sight, which fills its meter
    /// through Suspicious to Alerted.
    fn heist(read: bool) -> (RulebornReplay, Vec<u64>, Vec<State>, [usize; 3]) {
        let island = Island::example();
        let mut r = played(&island, 7, sim::MIN_TICKS, 3);
        let (lx, ly) = island.landings()[0];
        assert!(r.give(0, Kind::Land as i64, lx as i64 * 256 + 128, ly as i64 * 256 + 128), "the landing");
        let (mut sums, mut seen) = (Vec::new(), Vec::new());
        // Ticks with a zoned tile, a tile that hides a still crew member now
        // (cover's bit 4) and a guard that heard.
        let mut shown = [0usize; 3];
        loop {
            if r.w().unwrap().tick == 30 {
                assert!(r.give(0, Kind::MoveTo as i64, 2 * 256 + 128, 8 * 256 + 128), "the walk");
            }
            if read {
                for g in guard_views(r.w().unwrap()) {
                    assert!((0..=sim::ALERTED_AT).contains(&g.suspicion), "{g:?}");
                    assert!(0.0 < g.near && g.near <= g.mid && (g.far == 0.0 || g.mid <= g.far), "{g:?}");
                    assert!(g.cone > 0.0 && g.peripheral >= g.cone, "{g:?}");
                    // Rising is at once and falling is held, so a
                    // Suspicious guard's meter is below Investigating's mark.
                    if g.state == State::Suspicious {
                        assert!(g.suspicion < sim::INVESTIGATING_AT, "{g:?}");
                    }
                    if !seen.contains(&g.state) {
                        seen.push(g.state);
                    }
                }
                // The ground's sight (3D3-DT1-sight): every guard's zones,
                // one past the last and a negative index, and the cover.
                let w = r.w().unwrap();
                let tiles = (w.grid.width as usize) * (w.grid.height as usize);
                let views = guard_views(w);
                for gi in -1..=views.len() as i64 {
                    let z = zone_bytes(w, gi);
                    let awake = usize::try_from(gi).ok()
                        .and_then(|i| w.guards.get(i))
                        .is_some_and(|g| g.awake(w.tick));
                    assert_eq!(z.len(), if awake { tiles } else { 0 }, "guard {gi}: one byte a tile, or none");
                    assert!(z.iter().all(|b| b & !7 == 0), "guard {gi}: bits 0 to 2");
                    shown[0] += z.iter().any(|&b| b != 0) as usize;
                }
                let c = w.cover_tiles();
                assert_eq!(c.len(), tiles);
                assert!(c.iter().all(|&b| b >> 5 == 0), "cover: bits 0 to 4");
                shown[1] += c.iter().any(|&b| b & 16 != 0) as usize;
                for g in &views {
                    if let Some((x, y)) = g.heard {
                        assert!(x >= 0 && y >= 0 && (x as u16) < w.grid.width && (y as u16) < w.grid.height, "{g:?}");
                        shown[2] += 1;
                    }
                }
            }
            sums.push(r.w().unwrap().checksum());
            if !r.step() {
                break;
            }
        }
        (r, sums, seen, shown)
    }

    #[test]
    fn reading_the_guards_every_tick_leaves_the_replay_byte_for_byte() {
        let (read, read_sums, seen, shown) = heist(true);
        let (unread, unread_sums, _, _) = heist(false);
        assert!(shown.iter().all(|&n| n > 0), "the heist shows zones, cover and a guard that heard: {shown:?}");
        assert_eq!(read_sums, unread_sums, "the world drifted once its guards were read");
        let (a, b) = (read.recorded(), unread.recorded());
        assert!(!a.is_empty(), "a replay was recorded");
        assert_eq!(a, b, "the replay changed once its guards were read");
        // Pinned from main's code before `guards` grew its fields (the run
        // that reads nothing gives the same there), so a change to the sim
        // or the recorder shows here as well.
        assert_eq!((a.len(), sim::sha256::hex(&sim::sha256::sha256(&a))), (GOLDEN_LEN, GOLDEN_SHA.to_string()),
                   "the recorded replay");
        let h = Heist::decode(&a).expect("the replay reads");
        let verdict = sim::verify_on(&Island::example(), &h);
        assert!(verdict.is_ok(), "the server accepts it: {:?}", verdict.err());
        for s in [State::Unaware, State::Suspicious, State::Investigating, State::Alerted] {
            assert!(seen.contains(&s), "the heist shows a guard {s:?} (saw {seen:?})");
        }
    }

    const GOLDEN_LEN: usize = 697;
    const GOLDEN_SHA: &str = "afc82a085e3a6ed935d8a8a1399b9c7b6361c6f2c274084be6d06ad9d4e179a8";
}

#[cfg(test)]
mod alarm_step_tests {
    //! `alarm_steps` (plan D33): each rise of the alarm with its cause, read
    //! from the world without changing it.
    use super::{alarm_step_views, AlarmStepView, RulebornReplay};
    use ruleborn_sim as sim;
    use sim::events::Event;
    use sim::fixed::{Fx, FX_ONE};
    use sim::island::Island;
    use sim::replay::{Heist, Kind};
    use sim::World;

    fn heist_of(island: &Island) -> Heist {
        Heist { seed: 7, island: island.digest(), rules: sim::rules_version(), ticks: sim::MIN_TICKS, crew: 3,
                era: None, manifest: None, commands: Vec::new(), checksums: Vec::new() }
    }

    /// guard_view_tests' heist, the crew landed and one of them walking into
    /// the south guard's sight, played to the end; with `read`, the alarm's
    /// steps are read every tick.
    fn played(read: bool) -> (RulebornReplay, Vec<u64>, Vec<AlarmStepView>) {
        let island = Island::example();
        let heist = heist_of(&island);
        let mut r = RulebornReplay { world: Some(World::from_island(&island, &heist)), heist: Some(heist),
                                     island: Some(island.clone()), mismatch: 0, agreed: 0, era: None,
                                     universe: None, entry: (0, false), crossing: None };
        let (lx, ly) = island.landings()[0];
        assert!(r.give(0, Kind::Land as i64, lx as i64 * 256 + 128, ly as i64 * 256 + 128), "the landing");
        let (mut sums, mut steps) = (Vec::new(), Vec::new());
        loop {
            if r.w().unwrap().tick == 30 {
                assert!(r.give(0, Kind::MoveTo as i64, 2 * 256 + 128, 8 * 256 + 128), "the walk");
            }
            if read {
                steps = alarm_step_views(r.w().unwrap());
            }
            sums.push(r.w().unwrap().checksum());
            if !r.step() {
                break;
            }
        }
        (r, sums, steps)
    }

    #[test]
    fn reading_the_alarm_steps_every_tick_leaves_the_replay_byte_for_byte() {
        let (read, read_sums, steps) = played(true);
        let (unread, unread_sums, _) = played(false);
        assert_eq!(read_sums, unread_sums, "the world drifted once its alarm steps were read");
        let (a, b) = (read.recorded(), unread.recorded());
        assert!(!a.is_empty(), "a replay was recorded");
        assert_eq!(a, b, "the replay changed once its alarm steps were read");
        // One step for each level the log holds, in order, at its tick.
        let w = read.w().unwrap();
        let logged: Vec<(u32, u8)> = w.log.events.iter().filter_map(|&(t, e)| match e {
            Event::Alarm { level, .. } => Some((t, level)),
            _ => None,
        }).collect();
        let last = steps.last().map(|s| s.tick).unwrap_or(0);
        let seen: Vec<(u32, u8)> = logged.iter().copied().filter(|&(t, _)| t <= last).collect();
        assert_eq!(steps.iter().map(|s| (s.tick, s.level)).collect::<Vec<_>>(), seen);
        assert!(!steps.is_empty(), "the heist's alarm rises");
        // The example heist's alarm rises with the clock alone, every thirty
        // seconds from the start.
        for s in &steps {
            assert_eq!((s.cause, s.at, s.guard), ("Clock", None, None), "{s:?}");
            assert_eq!((s.tick - w.alarm_from) % sim::guard::ALARM_STEP_TICKS, 0, "{s:?}");
        }
    }

    /// The share-out, on a log written by hand: a bell that rang at once, the
    /// clock, a find, then a tick with all three (a bell under Delay coming
    /// due as thirty seconds pass and a body is found).
    #[test]
    fn each_level_gets_its_cause_and_place() {
        let island = Island::example();
        let mut w = World::from_island(&island, &heist_of(&island));
        let step = sim::guard::ALARM_STEP_TICKS;
        w.alarm_from = 0;
        let (b1, b2) = (w.grid.index(3, 2).unwrap(), w.grid.index(5, 6).unwrap());
        let alarm = |level: u8, found: bool| Event::Alarm { level, found };
        w.log.events = vec![
            (30, Event::Bell { crew: 0, tile: b1 as u16 }),
            (31, alarm(1, false)),
            (step, alarm(2, false)),
            (step + 50, alarm(3, true)),
            (2 * step - 100, Event::Bell { crew: 1, tile: b2 as u16 }),
            (2 * step, alarm(4, true)),
            (2 * step, alarm(5, true)),
            (2 * step, alarm(6, true)),
        ];
        let middle = |t: u16| Fx(t as i64 * FX_ONE + FX_ONE / 2);
        w.guards[0].knocked_out = true;
        w.guards[0].found = true;
        w.guards[0].at = sim::Point { x: middle(9), y: middle(4) };
        let s = alarm_step_views(&w);
        let got: Vec<(u8, u32, &str, Option<(i32, i32)>, Option<i32>)> =
            s.iter().map(|s| (s.level, s.tick, s.cause, s.at, s.guard)).collect();
        assert_eq!(got, vec![
            (1, 31, "Bell", Some((3, 2)), None),
            (2, step, "Clock", None, None),
            (3, step + 50, "Found", Some((9, 4)), Some(0)),
            (4, 2 * step, "Bell", Some((5, 6)), None),
            (5, 2 * step, "Found", Some((9, 4)), Some(0)),
            (6, 2 * step, "Clock", None, None),
        ]);
        // Two bodies found: the world cannot say which one a find was, so a
        // find has no place; the bells and the clock keep theirs.
        w.guards[1].knocked_out = true;
        w.guards[1].found = true;
        let s = alarm_step_views(&w);
        assert_eq!(s[2], AlarmStepView { level: 3, tick: step + 50, cause: "Found", at: None, guard: None });
        assert_eq!(s[0].at, Some((3, 2)));
        // Nothing logged, nothing to show.
        w.log.events.clear();
        assert!(alarm_step_views(&w).is_empty());
    }

    /// Under Delay a bell's ring comes late: two bodies found while a bell's
    /// ring is still on its way are two finds, and the bell's level comes
    /// when its ring does.
    #[test]
    fn a_bell_under_delay_rings_when_its_ring_comes() {
        let island = Island::example();
        let mut w = World::from_island(&island, &heist_of(&island));
        w.alarm_from = 0;
        let delay = 3 * sim::TICKS_PER_SECOND;
        let b = w.grid.index(3, 2).unwrap();
        w.log.events = vec![
            (100, Event::Bell { crew: 0, tile: b as u16 }),
            (120, Event::Alarm { level: 1, found: true }),
            (120, Event::Alarm { level: 2, found: true }),
            (100 + delay, Event::Alarm { level: 3, found: false }),
        ];
        let s = super::alarm_steps_with(&w, delay);
        let got: Vec<(u8, &str, Option<(i32, i32)>)> = s.iter().map(|s| (s.level, s.cause, s.at)).collect();
        assert_eq!(got, vec![(1, "Found", None), (2, "Found", None), (3, "Bell", Some((3, 2)))]);
    }
}
