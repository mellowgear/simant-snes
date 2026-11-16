# Simulation rules

What a port must reproduce. Data layouts are in [formats.md](formats.md); bugs (several change behaviour and
must be kept for accuracy) are in [bugs_and_glitches.md](bugs_and_glitches.md). `Rand(n)` = 0..n-1
(`Rand`, lagged-Fibonacci `Rand_Step`); `Rand_Min2(n)` = smaller of two draws.

## Tick and scheduler

The sim runs as its own preemptive task (`engine/sim/thread.asm`): run one `SimTick`, then wait until the
frame counter $B9 reaches 7 (?: speed setting). `SimTick` order:

| When | Job |
|---|---|
| every tick | `wSimTick`++ (wraps at $1000) |
| tick & $3F = 0 | both colony energies -1 (floor 0); food refill if `wSurfaceFood` < `wFoodRefillFloor` (`Sim_ScatterFoodCluster`) |
| tick & $1F = 0 | `SimScheduler`, phase (tick>>5)&3: 0 `CompactSurface` + census, 1 `CompactNestB` + black scent upkeep, 2 census, 3 `CompactNestC` + red scent upkeep |
| every tick | hazards: yard (Full Game), rain, antlions, spider; caterpillar on even ticks |
| every tick | `ColonyTick_All`, surface sweep, black nest sweep, red nest sweep, yellow ant |

Sweeps run from the last slot down to 0. Scent upkeep: nest scent -1 per cell, trail halved (< 8 -> 0),
entrance cells reseeded to $FF.

## Creature states

`Surf_StateTable` (20) and `NestB_StateTable` / `NestC_StateTable` (18). The next state always comes from
`PickNextState` (see Colony upkeep).

| # | Surface | Nest |
|---|---|---|
| 0 | forage: `Steer_Wander`, 1/8 -> 2 | wander; every 32 frames repick |
| 1 | go home (`Steer_Home`) | nurse: carry eggs down the gradient, eat from store |
| 2 | follow food trail; every 32 ticks -> 13; trail lost: 1/8 -> 0 else repick | exit (default) |
| 3 | carry food home, lay food trail (aux--) | carry food down, store it |
| 4 | go home (same as 1) | dig |
| 5 | scatter: random walk, k5/k9 calm down 1/8 | exit (default) |
| 6 | commanded (recruit) | commanded: steps only while the yellow ant is in this nest |
| 7 | raid: drop load, climb the enemy's nest scent | exit; as intruder steals stored food |
| 8 | egg: Rand(200)=0 dies | egg: ages, hatches at 8 |
| 9 | queen (head/tail pair) | queen: moves, lays |
| 10 | fight cloud | fight cloud |
| 11 | forage (alias of 0) | exit |
| 12 | wander by nest scent (< 110 -> go home) | exit |
| 13 | pause; Rand(4)=0 -> 2 | rest; every 16 frames repick |
| 14 | breeder: wander/go home; season > 100 -> 15 | breeder; season > 100 -> 15 |
| 15 | breeder ready: nest scent < 100 -> home; 1/season -> 16 | exit |
| 16 | mating flight: Rand(32)=0 flies off (deleted) | exit |
| 17 | error trap | drowning: Rand(100)=0 dies; dry -> repick |
| 18 | error trap | - |
| 19 | red leader (`RedLeaderAI`) | - |

On the surface, an ant on an entrance cell goes underground (`EnterNest`: nest (surface y, 1), heading 4).
In the nest, the default state climbs the exit gradient and leaves at row 0 (`Nest_ExitToSurface`, aux 120).

## Steering and scent

Moving surface states share one skeleton (`engine/sim/surface_move.asm`): steer, then look at the cell
ahead. Food (workers/soldiers) -> state 3, kind+1, aux 200; terrain > $50 -> `TurnRandom`; empty -> move and
lay nest scent from aux; nestmate -> turn; enemy -> `StartFight`; yellow ant -> `FightYellowAnt` (enemy) or
`JoinRecruits` (hungry, same colony).

| Steering | Rule |
|---|---|
| `Steer_Wander` | edge -> inward; else one 45-degree `TurnToward` step toward Rand(8) |
| `Steer_FollowFoodTrail` | highest own trail scent among 8 neighbours; all 0 -> random; own cell best -> $FFFF (lost) |
| `Steer_Home` | edge bounce; 1/4 random; else climb own nest scent, or when 0 head for the entrance (3/4) |
| `Steer_Command_Black` | yellow on surface -> rally point (yellow +-2); in a nest -> `Steer_Home` there |
| `Steer_Command_Red` | toward `wRedLeaderX/Y` |

`TurnToward` turns at most 45 degrees per tick (`TurnTowardTab`). Blocked headings are retried in order
0, +1, -1, +2, -2, +3, -3, +4. Scent is read on the 64x32 grid. Rain drops on open ground remove 20 scent.

## Food

- Surface piles $48-$4B (1-4 units); `TakeFood` takes one. Clusters: `Sim_ScatterFoodCluster` drops a disc of
  radius Rand(8)+5.
- Carriers lay food trail as they walk home; the yellow ant's trail starts at 200 and drops 1 per step to 10.
- In the nest, carriers walk down the gradient; at the bottom or every 16 frames they store food ($10-$13,
  `NestB_DepositFood`). If Rand(100) > energy they eat one unit instead.
- Eating from a store: every (population + soldiers)/16 meals the colony energy +1 (max 100).
- Energy drains 1 per 64 ticks, and 1 per (population/32) eggs laid (`NestB_EnergyDrain`).

## Digging

Only workers (2) and soldiers (6) dig (state 4). They head down the gradient; on soil ahead `Nest_CanDig`
digs it if the cells above and below are soil and 1 <= x <= 62 (tunnels stay one tile tall); the digger
becomes excited (kind+3) and state 5. Row 0 becomes an exit ($18), deeper cells tunnel 0-7. Each dig
updates the dug count/centroid (the queen walks to the centroid) and the exit gradient. Bottom row (63) -> give up.

## Fights

`StartFight`: the attacker is deleted, the defender's slot becomes a fight cloud (kind 14, state 10, aux =
winner). Each tick Rand(16)=0 resolves it: the winner takes the slot, a corpse goes on the cell.
`FightWinner(A = defender, X = attacker)`: A wins if Rand(10) < `FightOdds[class(A)][class(X)]`.

| Defender \ attacker | worker | soldier | breeder | queen |
|---|---|---|---|---|
| worker (k0-3, 5) | 5 | 2 | 7 | 3 |
| soldier (k6, 7, 9) | 8 | 5 | 9 | 4 |
| breeder (k4, 8) | 3 | 1 | 5 | 2 |
| queen (k12, 13) | 7 | 6 | 8 | 5 |

In the nest, an intruder with no target steals stored food; a lone egg is grabbed and carried off.

## Yellow ant

- Energy 0-100; hungry at <= 30; drains every `wYellowDrainPeriod` ticks (and 1 per 2 steps on orders),
  -1 more in nest water. At 0: eats carried food (back to 100) or `wYellowStarveCounter`++; 100 -> starved.
- A hungry yellow ant bumped by a nestmate is fed (+energy, message $26).
- B-menu (`YA_DoMenuCommand`): 1/2/3 recruit 5/10/all, 4/5 release half/all, 8 dig new nest (winged female
  on the surface), 9 lay eggs (queen). Recruits enter state 6 (`Black_Recruit`).
- Fight (`FightYellowAnt`): start chance `wYellowWinChance` = (energy + black pop - red pop)/8 +
  `YellowFightOddsTable[wFightClassPair]` (pair from `FightOddsIndex`), min 0; each button
  press during the cloud adds 1; wins if Rand(100) < chance. Costs 10 energy.
- Deaths (`YA_Die`): 0 battle, 1 spider, 2 antlion, 5 stepped on, 6 mower, 7 drowned, 8 starved, 10 outlet.
  Lives--; at 0 game over, else rebirth as a chosen nest/surface ant.

## Hazards

| Hazard | Rules |
|---|---|
| Spider | Rand(300)=0 spawns. States: 0 wander, 1 stalk (Rand(20) turn, Rand(50) -> 0), 2 chase (drop at > 64 away, eat within 2), 3 eat (rest 50), 4 flee, 5 dying (10 ticks, then food). Every 4 ticks: 9 neighbours occupied -> killed; 5-8 -> flee |
| Antlion | up to 6 pits (5 run). Idle: probe centre + one neighbour, eat what is there, mouth 50 ticks; 7+ of 8 neighbours occupied -> removed |
| Caterpillar | every 2nd tick, outdoors; 6 segments; 6+ ants round the head eat it -> 6 food |
| Snails | 3; 1/4 per tick move; harmless |
| Rain | outdoors, `wRainTimer`. Raining: 1/10 per tick flood rises a row (to row 4), drowning both nests' rows (state 17); dry: 1/5 per tick drains a row. Entrances reopen after |
| Mower / human | Full Game: in the yellow ant's section each surface ant dies 1/4, spider 3/4, yellow 1/2; rectangle squash every 3 ticks; other sections lose strength/4 |

## Colony upkeep

`ColonyTick_All` every tick: `BlackColonyTick` / `RedColonyTick` pick a behaviour row, then
`PickEggCaste` and `PickDefaultState`.

| Black row | When |
|---|---|
| 0 raid | energy < 10 and black/2 > red, or black > 100 and black/3 > red |
| 5 | energy < 30 |
| 4 | energy < 50 |
| 3 | dug cells < population |
| 2 | population*2 > dug cells |
| 1 | otherwise |

Red adds a random raid (1/4096 per tick when red > 20 and > black) and row 4 with >= 20 breeders.

`PickNextState`: worker/soldier, behaviour panel on -> `NextStateTab_Worker/Soldier[row][Rand(8)]`:

| Row | Worker | Soldier |
|---|---|---|
| 0 | 1 2 7 7 7 7 7 7 | 7 x8 |
| 1 | 4 1 1 1 4 2 2 2 | 1 2 2 2 2 2 2 2 |
| 2 | 13 13 13 4 4 4 2 2 | 2 2 2 4 4 2 2 2 |
| 3 | 13 13 4 4 4 4 4 2 | 2 4 4 4 4 4 4 2 |
| 4 | 1 1 1 2 2 2 2 2 | 2 x8 |
| 5 | 1 2 2 2 2 2 2 2 | 2 x8 |

Panel off: `wBlackDefaultState` (the forage/dig/nurse group furthest below its slider share -> 2/4/1). Other
kinds: `DefaultStateByKind` (egg 8, nurse 1, breeders 14, queen 9, cloud 10, carriers 3, excited 5).

Castes: `PickEggCaste` hatches the group furthest below its target share (Auto 60/40/0/0
workers/soldiers/males/females; Full Game with black pop >= 80: 0/0/50/50). Eggs age every 32 ticks (pop
<= 2) or 128, hatch at 8. Red eggs use `RedEggKindByRow[row][Rand(8)]` (Scenario: `...Scenario`).

Queen: acts every 64 frames, walks to the dug centroid, every 16 ticks lays if Rand(128) < energy; no
energy -> she dies. Queen death ends a scenario (`CountKinds`; `wEndFlags`).

## Mating flight

| | Black | Red |
|---|---|---|
| Starts when | Full Game only, pop >= 100, >= 20 breeders | pop >= 80, > 20 breeders |
| Season | `wBreedSeasonBlack` = 200, counts down | `wBreedSeasonRed` |

Breeders go 14 -> 15 while season > 100, then fly off in 16 (capped at 50 flown). Full Game: 15/16 of flyers
count as new colonies, spent by the section sim.

## Red invasion through the tunnel

`NestB_DigCell`: once the red nest has > 100 dug cells, a dig deeper than y $35 has 1/64 to make tile $14 in
both nests. A red digger reaching $14 leaves the red table and is added to the black nest as a red carrier
(state 3). See bugs for the slips in this path.

## Full Game sections

`Yard_SectionSim` every 32nd yard tick: the current section's strength = live population (cap 250). Others:
pressure = +3 per black, -3 per red among self (counted twice), N, E, S, W; black += pressure, red -=
pressure; <= 0 wiped; at 250 may spread (black 1/10, red 1/8) to a section within 2. Red wiped at (6,6)
reseeds at (2..5, 0) strength 20. Win: B.Area 49, R.Area 0 (details and ending in
[full_game_win.md](full_game_win.md)). Loss: black < 2 cells with no queens, eggs or breeders, or no lives.
