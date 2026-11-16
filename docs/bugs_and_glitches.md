# Bugs and glitches

Real bugs in SimAnt's code, found while disassembling it. **None of them are fixed in this repository**: the
source builds the original ROM byte for byte, bugs included. The "possible fix" lines are for modders, as in pret's docs. Each entry says what goes wrong in play, shows the
code, and gives a fix. Addresses are `bank:address` in the original ROM; routine names are the ones in
`labels.txt`. **Verified** means the code was re-read and the effect seen in an emulator run (savestate and
values given); **Verified (code)** means the code is certain but the run did not reach it.

Background you need: creatures live in parallel byte arrays at `$7F:C000` (x), `$7F:C3E8` (y), `$7F:C7D0`
(state), `$7F:CBB8` (flags: bit 7 red, bits 3-6 kind, bits 0-2 heading) and `$7F:CFA0` (aux: the scent budget
or a counter), indexed by X. The code runs with the data bank set to `$7F`.

## Contents

- [Trail follower clears creature 0's scent budget instead of its own](#trail-follower-clears-creature-0s-scent-budget-instead-of-its-own)
- [Giving up a trail wears down the wrong scent cell](#giving-up-a-trail-wears-down-the-wrong-scent-cell)
- [Black ants entering their nest keep a stale scent budget](#black-ants-entering-their-nest-keep-a-stale-scent-budget)
- [Nest-scent wanderers and ready breeders always smell the red nest](#nest-scent-wanderers-and-ready-breeders-always-smell-the-red-nest)
- [Food carriers walk through other creatures](#food-carriers-walk-through-other-creatures)
- [The black nest floods by the red dig count](#the-black-nest-floods-by-the-red-dig-count)
- [The red nest dig eats food at the wrong place and spawns into the black nest](#the-red-nest-dig-eats-food-at-the-wrong-place-and-spawns-into-the-black-nest)
- [Nest entrances are never seen as plugged](#nest-entrances-are-never-seen-as-plugged)
- [Spider's indoor check reads tile (0,0)](#spiders-indoor-check-reads-tile-00)
- [Only five ant lions ever run](#only-five-ant-lions-ever-run)
- [The mower leaves ghosts in the occupancy map](#the-mower-leaves-ghosts-in-the-occupancy-map)
- [Nest offspring are spawned with stale arguments](#nest-offspring-are-spawned-with-stale-arguments)
- [Humans only wander when standing in the mower's section](#humans-only-wander-when-standing-in-the-mowers-section)
- [A covered ant-lion pit ends the whole ant-lion tick](#a-covered-ant-lion-pit-ends-the-whole-ant-lion-tick)
- [Sim_Sin never makes a value negative](#simsin-never-makes-a-value-negative)
- [The yellow ant's leave-nest fallback ignores its heading table](#the-yellow-ants-leave-nest-fallback-ignores-its-heading-table)
- [Wall-following starts from a garbled distance](#wall-following-starts-from-a-garbled-distance)
- [Rebirth as a red-nest ant puts the yellow ant on the surface](#rebirth-as-a-red-nest-ant-puts-the-yellow-ant-on-the-surface)
- [Dropping a pebble: two slips](#dropping-a-pebble-two-slips)
- [The close-up view loads its object tiles over nothing](#the-close-up-view-loads-its-object-tiles-over-nothing)
- [An odd breeder share is rounded down](#an-odd-breeder-share-is-rounded-down)
- [Drowning in the red nest: wrong stat and swapped clears](#drowning-in-the-red-nest-wrong-stat-and-swapped-clears)
- [Nest intruders are miscounted](#nest-intruders-are-miscounted)
- [Nav_CanEnterCell reads the red nest for the black nest](#nav_canentercell-reads-the-red-nest-for-the-black-nest)
- [Cell_IsPassable returns a stale answer on the surface](#cell_ispassable-returns-a-stale-answer-on-the-surface)
- [The spider's reverse step checks a stale look-ahead](#the-spiders-reverse-step-checks-a-stale-look-ahead)
- [The mower's rectangle misses spiders on its far edges](#the-mowers-rectangle-misses-spiders-on-its-far-edges)
- [Black diggers never check the cell they dig into](#black-diggers-never-check-the-cell-they-dig-into)
- [Red dead-end workers write a state into the wrong slot](#red-dead-end-workers-write-a-state-into-the-wrong-slot)
- [Unused and dead code](#unused-and-dead-code)
- [Where the manual is wrong](#where-the-manual-is-wrong)
- [Home](#home)
- [Sim core](#sim-core)
- [UI](#ui)


## Trail follower clears creature 0's scent budget instead of its own

**Verified.** In the "follow food trail" handler (state 2, `$02:BB22`), the branch at `$02:BBC0` changes the
ant's state and means to clear its aux byte, but the store has no index, so it always clears the aux of
creature slot 0. The ant keeps its old budget (and keeps laying scent from it); whatever sits in slot 0 loses
its own. A few lines further on, the same pattern is written correctly.

```asm
	sta LC7D0,x            ; $02:BBBD  state of this ant
	stz LCFA0              ; $02:BBC0  bug: aux of slot 0, not of this ant
	...
	sta LC7D0,x            ; $02:BC08
	stz LCFA0,x            ; $02:BC0B  the correct form
```

**Possible fix (not applied):** `stz LCFA0,x` at `$02:BBC0` (same length: `9E A0 CF`).


## Giving up a trail wears down the wrong scent cell

**Verified (call site); the callee's halving is from reading the code.** When a trail follower gives up, it erodes
its colony's trail under it. The scent layers have one cell per 2x2 tiles, and the erosion routine
`$03:9419` already converts tile coordinates to cell coordinates. The caller halves them first, so the routine
erodes cell (x/4, y/4): a cell in the top-left quarter of the map, far from the ant.

```asm
	lda LF1D9              ; $02:BC10  x in tiles
	lsr a                  ;           x / 2  (bug: the callee halves again)
	tax
	lda LF1DB              ; $02:BC15  y in tiles
	lsr a                  ;           y / 2
	tay
	lda LF1E5
	and #$0080             ;           colony (bit 7 of the flags)
	jsl L39419             ; $02:BC20  WearTrail(x, y, colony)
```

**Possible fix (not applied):** drop the two `lsr a` (pass tile coordinates like the other callers).


## Black ants entering their nest keep a stale scent budget

**Verified (stores and loads); effect reported.** `EnterNest` (`$02:C02B`) fills the `NestB_Add` /
`NestC_Add` argument block `wNestAddX`..`wNestAddAux` from the arriving ant. The black path stores the aux
byte to `wSpawnAux` (`$7F:EFD5`, the `Creature_Spawn` argument) instead of `wNestAddAux` (`$EFDF`), which
`NestB_Add` reads, so a black ant enters the nest with whatever aux the last writer of `wNestAddAux` left
(a red ant entering, `Creature_Spawn`, the nest code).

```asm
	lda wSurfaceAux,x      ; $02:C078  aux of the arriving ant
	sta wSpawnAux          ; $02:C07D  black path stores here ...
	...
	sta wNestAddAux        ; $02:C0E3  ... red path stores here
	...
	lda wNestAddAux        ; NestB_Add reads only this one
```

**Possible fix (not applied):** `sta wNestAddAux` at `$02:C07D` (same length).


## Nest-scent wanderers and ready breeders always smell the red nest

**Verified.** States 12 (`St12_NestScentWander`, `$02:B0B8`) and 15 (`St15_BreederReady`, `$02:AF4F`) pick the
scent layer with `beq` on the whole flags byte, not bit 7, so every live creature reads `wRedNestScent`.
Runtime (`c5_head`, 30 black and 4 red breeders in state 15): `St15_BreederReady` runs within 18 frames, the
black branches `$02:AF7F` / `$02:B0E8` never run in 20000 frames.

```asm
	lda wSurfaceFlags,x
	rep #$20
	beq @Black             ; bug: whole byte, never zero for a live creature
```

**Possible fix (not applied):** `and #$0080` before the `beq`, as `St15_BreederReady_CheckSeason` does.

## Food carriers walk through other creatures

**Verified.** `St3_CarryFood` (`$02:B9EA`) checks only the terrain of the next cell and stores itself into the
surface occupancy map (`$02:BAB4`) without reading it, so it stacks on other creatures and hides them from
collision and fight checks. Runtime (`c5_head`, 1 frame): cell (108,15) holds slots 58, 86 (state 3) and 514,
the occupancy byte only `$9E` (slot 58); six more cells stacked the same frame.

```asm
	cmp #TERRAIN_ENTRANCE
	beq St3_CarryFood_Passable
	bcc St3_CarryFood_Passable  ; terrain only
	...
	sta a:$00,x            ; $02:BAB4  occupancy overwritten
```

**Possible fix (not applied):** `lda a:$00,x / bne` (turn) before moving, like the other movers.

## The black nest floods by the red dig count

**Verified.** `NestB_DigCell` gates its 1-in-64 "deep cell becomes water (`$14`)" roll on `wRedDugCells`
instead of `wBlackDugCells` (the red twin has no roll). Runtime: `b1_win` has black 107 / red 30 dug cells, so the
black nest never floods; `c8_head` has black 14 / red 201, so it does.

```asm
	lda wRedDugCells       ; bug: red count in the black routine
	cmp #$0064
	beq @UpdateTiles
	bcc @UpdateTiles
```

**Possible fix (not applied):** `lda wBlackDugCells`.

## The red nest dig eats food at the wrong place and spawns into the black nest

**Verified (code).** `NestCSt4_Dig` eats stored food at (`wNestBDoDigArgA`, `wNestBDoDigArgY`) — ArgA is the
flags, not x (black uses `wNestDigTargetX/Y`). On water (`$14`), `NestCSt4_Dig_SetTile` (`$02:F0A0`) fills
`wSpawn*`, calls `NestB_Add` (black table, stale `wNestAdd*`) and writes `wBlackNestOccupancy`. Not reached in
60k frames of `c5_head`.
**Possible fix (not applied):** `wNestDigTargetX/Y`; `NestC_Add` with `wNestAdd*` and `wRedNestOccupancy`.

## Nest entrances are never seen as plugged

**Verified.** `Scent_SeedBlackNestEntrances` (`$03:9269`) looks for a pebble (`$51`) on each entrance with
`MapIndex64` into the 128-wide surface map; the red twin (`$03:92C2`) also reads `wBlackNestTerrain`. Runtime
(`b6_head`, ran after 424 frames): black entrance (12,32) tests tile `$00` (real tile `$50`), red (98,32)
reads `$2E`. Both nests are always seeded at `$FF`, pebble or not.

```asm
	jsl MapIndex64         ; bug: surface map is 128 wide
	lda wSurfaceTerrain,x  ; red twin: lda wBlackNestTerrain,x
	cmp #$0051
```

**Possible fix (not applied):** `MapIndex128` in both, `wSurfaceTerrain` in the red one.

## Spider's indoor check reads tile (0,0)

**Verified (code).** The spider is removed when it stands on terrain above `$90`
(indoor walls). The check at `$03:E119` loads `lda $6000` with no index, so it always tests the terrain at
tile (0,0) instead of the spider's tile. **Possible fix (not applied):** `lda $6000,x`.


## Only five ant lions ever run

**Verified (code).** The ant-lion arrays (`$7F:E882` x, `$E88E` y, `$E89A` state …) and the level list
at `$7F:EE8A` hold 6 entries, but the tick loop stops at 5 (`Antlion_Create` stops incrementing the count at 5). A sixth or later pit lands in slot 5,
is drawn, but never eats. The shipped scenario 3 list has gaps, so the game never hits it.


## The mower leaves ghosts in the occupancy map

**Verified (code).** The mower's sweep (`SquashRect`, around `$03:EEB7`) kills creatures in a 16x8 or
8x16-tile rectangle by clearing their flags and placing a corpse, but does not clear their cells in the surface
occupancy map at `$7F:0000`. Those cells stay "occupied" by creatures that no longer exist until something
overwrites them. The mower's 1-in-4 first-tick kill does clear them (`$03:EF62`).


## Nest offspring are spawned with stale arguments

**Verified (code).** `NestB_SpawnOffspring` (`$02:D221`) and `NestC_SpawnOffspring` (`$02:E91A`) fill
`wSpawnX`..`wSpawnAux` (`$7F:EFCD`) and call `NestB_Add` / `NestC_Add`, which read `wNestAdd*` (`$7F:EFD7`).
The only caller (`NestB_Intruder_Resolve`, queen kind) was not reached in 200k frames of `b3_head`;
`wSpawnX/Y/State` still hold their fill value `$55` in every saved state.
**Possible fix (not applied):** store to `wNestAdd*` instead.

## Humans only wander when standing in the mower's section

**Verified (code).** `Human_SteerToMower` (`$03:EDB0`) means to take `|dx|` and `|dy|` but negates only
the non-negative values, storing `-|d|`. The unsigned "less than 2" tests then pass only for 0, so the human
picks a random heading only when it is in the mower's own section, not within one section of it.
**Possible fix (not applied):** `bpl` instead of `bmi` before each `eor #$FFFF / inc a`.


## A covered ant-lion pit ends the whole ant-lion tick

**Verified (code).** In `Antlion_TickAll` (`$03:96D7`), a pit covered by a pebble or food (`$03:972C`)
jumps to the routine's `rtl` instead of the next pit, both when the 1-in-512 relocation roll fails and after
a relocation. Ant lions later in the list do nothing that tick. Separately, after `Antlion_Remove` compacts
the arrays the loop still steps to the next index, so the ant lion that moved into the freed slot skips a tick.
**Possible fix (not applied):** jump to `Antlion_StateClose_NextPit`; after a removal, do not increment.


## Sim_Sin never makes a value negative

**Verified (against the ROM table).** `Sim_Sin` (`$03:8DBA`) reads the 256-word `SineTable` (`$03:8FE9`) with a
byte index, and "negates" with `eor #$0000 / inc a` (`$03:8DF3`), only for angle low byte `$7F`. Modelled on the
ROM table: angle 16 -> 6392 (true 12539), 63 -> 9216 (32757), 160/192/224 -> +12539/+32767/+12539 (should be
negative). So `Sim_ScatterFoodCluster` drops food only south of the disc centre, and the spider's long look
(`$03:E325`) only probes cells south of itself.

```asm
	eor #$0000             ; bug: does nothing
	inc a
```

**Possible fix (not applied):** `and #$00FF / asl a / tax / lda SineTable,x`, no fold.

## The yellow ant's leave-nest fallback ignores its heading table

**Verified (code).** In `YA_LeaveNest`, the loop at `$03:C8F2` does `asl a` then `lda $02:80AD,x` with no
`tax`, so X is left over from the previous pass (heading*2) instead of the loop counter. The 8 headings are not
tried in the table's order and some may be tried twice, others never. **Possible fix (not applied):** `tax`
after the `asl a`.


## Wall-following starts from a garbled distance

**Verified (code).** `Nav_WallFollowStep` (`$03:CAC1`) sets up `DistSq` as `F583 = F4EF`,
`F585 = F4EF` (should be `F4F1`), `F587 = F4F1` and then `F587 = F4F5`, `F589 = F4F3`. The first distance
(`wNavWallFollowStepStartDist`) is computed between (x, x) and (target y, target x).
**Possible fix (not applied):** `F585 = F4F1`, `F587 = F4F3`, `F589 = F4F5`.


## Rebirth as a red-nest ant puts the yellow ant on the surface

**Verified (code).** In `YA_Die_Finish` (`$03:D4B5`), the last search (a red-nest adult) is a copy of
the surface search: it clears the cell with `MapIndex128` in the surface occupancy map and sets the layer to
`LAYER_SURFACE`, at the red-nest coordinates. Its flag test (`$08-$67`) only accepts black ants, so it can only pick a black intruder in the red nest. **Possible fix (not applied):** `MapIndex64`,
`wRedNestOccupancy` and the red nest layer.


## Dropping a pebble: two slips

**Verified (code).** `YA_DropPebble` (`$03:AB1D`): when `DirToTarget` returns 0 or less, `$03:AB60` loads
`wYellowHeading` but never stores it to `wYACarryBaseDir` (the food and egg drops do), so the scan starts from the
stale value. And when the ant's own cell is open (`$03:AC6D`) it sets A = 1 and jumps to `@finish` without
setting the found flag `wYACarryFound`, so nothing is dropped. **Possible fix (not applied):** `sta wYACarryBaseDir`
after the load; `sta wYACarryFound` before the branch.


## The close-up view loads its object tiles over nothing

**Verified (?).** `LoadCloseUpViewGfx` (`$00:C06C`) decompresses `CloseupObjectsGfx` and then `FontSmallGfx`
to the same buffer (`$7E:2000`) with no `DmaToVram` between. Runtime (`scen1_start`): VRAM `$C000-$CFFF` holds the
font, `$D000-$DFFF` the second half of the object sheet; its first half (109 non-empty tiles) is nowhere in VRAM.
May be deliberate (only half the sheet used).

```asm
	lda #^CloseupObjectsGfx
	ldy #.loword(CloseupObjectsGfx)
	jsr Decompress         ; -> $7E:2000
	lda #^FontSmallGfx
	ldy #.loword(FontSmallGfx)
	jsr Decompress         ; overwrites the first $1000 bytes
	ldx #$2000
	ldy #$6000
	jsr DmaToVram
```

**Possible fix (not applied):** a `DmaToVram` after the first `Decompress`, and the font to another address.

## An odd breeder share is rounded down

**Verified.** `StoreCasteRatios` (`$00:CEDB`, every control-panel click) writes half the breeder share to both
`wCasteBreedersA` and `wCasteBreedersB`; the panel shows their sum, so an odd value loses 1 (no compounding: the
next click recomputes). Runtime: `b2_head` holds $7E027E/0280/0282/0284 = 64/35/0/0 (1% became 0), `b1_win`
56/39/2/2 (5% became 4); the shares total 99.

```asm
	lda wCastePanelC
	lsr a
	sta wCasteBreedersA
	sta wCasteBreedersB    ; bug: C/2 twice
```

**Possible fix (not applied):** store `C - C/2` to `wCasteBreedersB`.

## Drowning in the red nest: wrong stat and swapped clears

**Verified (code).** `NestCSt17_Drowning` counts black ants in `wStatRedDrowned` (`$02:E36A`; the black twin
uses `wStatBlackStarvedDrowned`), and it swaps the two clears: the slot index clears the occupancy map and the
cell index (0-4095) clears `wRedNestFlags`, so the drowned creature stays alive and a byte past the 500-slot
array is zeroed. Not reached (`$02:E309`) in 40k frames of `c5_head` or `b3_long_win`.

```asm
	ldx wSweepIndex
	stz wRedNestOccupancy,x        ; bug: slot index into the map
	ldx wNestSt17DrowningCellIndex
	stz wRedNestFlags,x            ; bug: cell index into the flags
```

**Possible fix (not applied):** swap the two `ldx`; count black ants in the black stat.

## Nest intruders are miscounted

**Verified (code).** `NestB_Creature_RedCreature` counts a red creature in the black nest with
`tax / inc wSurfaceStateCountRed,x` and no `asl` (the other count sites have one), so it bumps a misaligned
word; `NestC_Creature_BlackCreature` counts black creatures in the red nest into the red counters.
**Possible fix (not applied):** `asl a` before `tax`; use `wSurfaceStateCountBlack` for black.

## Nav_CanEnterCell reads the red nest for the black nest

**Verified (code).** On row 0 the digger rule tests the cell below with `lda wNavCanEnterArgLayer / bne @red_below`;
the layer is 2 (black) or 3 (red), never 0, so it always reads `wRedNestTerrain`.
**Possible fix (not applied):** `cmp #LAYER_RED_NEST / beq @red_below`.

## Cell_IsPassable returns a stale answer on the surface

**Verified (code).** A passable surface cell does `lda #1 / bra @done`, and `@done` reloads
`wCellIsPassableResult`, so the answer is whatever the previous call stored.
**Possible fix (not applied):** `sta wCellIsPassableResult` before `bra @done`.

## The spider's reverse step checks a stale look-ahead

**Verified (code).** In `Spider_State4_Wander` the reverse branch sets the new position but not
`wSpiderProbeX/Y`, then tests `Spider_CanMoveTo` on the last forward look-ahead.
**Possible fix (not applied):** compute the probe on the reverse path too.

## The mower's rectangle misses spiders on its far edges

**Verified (code).** `Hazard_SquashRect` tests ants and the yellow ant with `beq ok / bcs skip` (edges
inclusive) but the spider with `bcs skip` only, so a spider on the right or bottom edge survives.
**Possible fix (not applied):** `beq` before the spider's `bcs`.

## Black diggers never check the cell they dig into

**Verified (code).** `NestSt4_Dig_NotSoil` clears its own occupancy cell and then re-reads that same cell
(X is still `wNestDigCellIndex`) for the "red or yellow ant ahead" test. It always reads 0, so the
`Nest_CheckBlocked` fight never runs and the digger overwrites whatever occupies the target cell.
The red twin and `NestSt_Default` load the target index first.
**Possible fix (not applied):** `ldx wNestDigTargetIndex` before the re-read.

## Red dead-end workers write a state into the wrong slot

**Verified (code).** In `NestCSt_Default`, a worker or soldier (kind 2/6) that hits a wall sets
`wRedNestState,x = NEST_ST_DIG`, but X still holds `wNestStDefaultCellIndex` (0-4095), not the slot. Some other
creature's state (or a byte past the table) becomes 4, and this worker keeps its state.
Kinds 5/9 reach that store via `NestCSt_Default_Excited`, which loads the slot first.
**Possible fix (not applied):** `ldx wSweepIndex` at `NestCSt_Default_WorkerDigs`.

## Unused and dead code

Not bugs in play, but code the shipped game can never run (**reported**):

- **Possessing the spider.** Every branch that tests `$7E0266 == 1` is dead, along with yellow-ant death causes
  3 and 4 (no popup); the only store of a nonzero value sits in unreachable bytes at `$03:8AF3`. It looks like
  a cut feature to play as the spider (the PC version's "Exchange" into other insects).
- **Menu command 13** (`$03:D857`, a rectangle sweep): the B-menu only produces commands 1-5, 8 and 9.
- **Stub routine** `$03:E514` is a bare `rtl`, still called from `$E554`, `$E6E9`, `$E709` and `$EB9E`.
- **A second Full Game win path.** `$03:F276` sets the "won" bit in `$7E02A7` when `$7FEB4E` is nonzero, but
  nothing ever sets `$7FEB4E` (it is only cleared, at `$03:8869`), and the Full Game handler (`$00:A787`)
  ignores that bit anyway. The real win is B.Area (`$7E02ED`) = 49 and R.Area (`$7E02EF`) = 0: every one of the
  49 cells holds black ants and none holds red. There is no human counter; "drove out the humans" is only text.
  (Found in the code by the c5 play run; the win flow is in `docs/full_game_win.md`.)
- **`$7FE73C`** is counted up by the Full Game background pass but never read.
- **Dead conditionals:** `$03:984E` (`bne` to the next instruction), `$03:DD1A-DD1E` (both paths meet), and the
  "energy below 10" test at `$03:B1C2`, already covered by an earlier "30 or less" test.
- **More dead code (static read, wave 3):** `Yard_SectionSim` `$03:F25B` (all three branches land on the next
  store, which writes `wBlackCells` and then `wRedCells` to the same `wYardSectionCellsLast`); `Sim_InitHazards` `$03:91E9`
  (computes A*16+X and compares with `$25`, result unused); lone `rtl` bytes after the game-over spin loops
  (`$03:D4F8`, `$D6A7`, `$D6B6`); the `wYellowPossessActive` tests at `$03:C77A` and `$03:BE5B` (no call follows);
  `YA_AddEnergy`'s `cmp #0/#1/#2` chain at `$03:B1D3` (every path meets); `Rand(2)` then `beq` to the next
  line at `$03:C2F3` (it only advances the RNG); unreachable bytes `$03:C27E-C288`; `YA_Die_Finish`'s female and
  non-female game-over branches are identical.
- **Bank $00 dead code (static read, wave 7):** code bytes after `HexDigits` (`$00:C64A`), after
  `BufferHexNibbleNoLead` (`$00:C681`) and before `CompareStringPrefix` (`$00:CA78`); in video.asm before
  `QueuePaletteRow` (`$00:88FF`) and after `Mode7_ScaledSin`; after `NestCameraToMapIndex` (`$00:EBB6`);
  `lda #$FF / sta wMenuSelection` after the `jmp GM_House` in `House_CancelOrExit` (`$00:DA32`); `bra @clicked`
  after an `rts` in `MapView_ClickJump` (`$00:A354`).
- **`Rain_Tick` `$02:956E`:** `Rand(50)` then `bne` to the next line (only advances the RNG).
- **`Antlion_FindAtUnref` `$03:99C3`** (never called) is broken anyway: `cmp $000000` (memory, not `#0`) as the
  loop test, and `wAntlionX`/`wAntlionY` read without `,x`.


## Where the manual is wrong

The code disagrees with the instruction booklet (**reported**):

- Snails never touch scent; they are only moving obstacles (terrain tiles `$70-$73`).
- A caterpillar is eaten when 6 creatures surround its head, not "about 15 ants".
- The spider dies only when all 9 cells around it are occupied (by ants of either colony).
- Cat paws, bicycle tires and children's hands have no code of their own; the only "stepped on" death is the
  mower's rectangle.
- The mower's "grinds up 1/4 of the ants it touches" is exact only on its first tick in your section; after
  that it kills everything in its path. In other sections it quarters both colonies' populations.
- Mating flight (**verified**, `c1_head`: `$02:9E5C` hit at pop 102, 13+16 breeders): the black rule matches
  (Full Game only, `wBlackPopulation` >= 100 and males + females >= 20, `BlackColonyTick`). The red colony
  (`RedColonyTick`) needs only 80 ants but 21 breeders, in any mode.

## Debug menu

**Seen in play** (run d1). Holding L+R on pad 1 and both mouse buttons on a mouse in port 2 as the main menu
opens adds MARRIGE (sic), FULL END, SCENARIO END, GAME OVER and SOUND. MARRIGE (from the Japanese for "nuptial flight") plays the scenario-won mating-flight cutscene (modes $30-$35).
It then goes to the scenario select (mode $17); with no scenario set up that falls through to `GM_BuildMap` ($1A),
which shows a black screen. Normal play never gets there.

## Sim core

**Red never picks its hunger row.** **Verified (code).** `RedColonyTick` (`$02:A0F9`) loads the red energy
for the "< 50" test but has no `cmp #$32`; the carry is still set from the `cmp #$1E` just before, so the
`bcs` is always taken and behaviour row 4 is never chosen for hunger (black's twin has the `cmp`).

```asm
RedColonyTick_NotStarving:  lda wRedColonyEnergy
	bcs RedColonyTick_NotHungry    ; bug: no cmp #$0032
```

**Possible fix (not applied):** add `cmp #$0032` before the `bcs`.

**Ants leaving a full surface table overwrite another array.** **Verified (code).** `Surf_AddBeside`
(`$02:8404`) writes the new creature at index `wSurfaceCount` before checking the count. `Surface_Add` lets
the count reach 1000, so a nest exit at that point writes `wSurfaceX+1000` = `wSurfaceY[0]` and so on: creature 0's
y, state, flags and aux get the new ant's fields. At 999 the creature is written but not counted.
**Possible fix (not applied):** compact and test the count before the writes.

**A fight against a ghost cell deletes the attacker.** **Verified (code).** `StartFight` (`$02:C11A`) frees the
attacker's slot first, then looks for the defender with `FindSurfCreatureAt`. When the occupancy byte has no
creature behind it (the mower's ghosts, above), nothing is found and the attacker is simply gone.

**The fight winner vanishes from the occupancy map.** **Verified (code).** When a fight cloud resolves,
`St10_Fight` restores the winner in the cloud's cell and then calls `PlaceCorpse` at the same cell, which ends
with `stz` on that SurfOcc byte. Until the winner moves, others see the cell as empty and can step onto it.

**Corpses eat food.** **Verified (code).** `PlaceCorpse` (`$02:C379`) writes the corpse tile over anything but
an entrance, food piles included, without lowering `wSurfaceFood`; the food count then stays too high and the
food refill in `ColonyEnergyTick` comes later than it should. A recycled old corpse becomes ground `$00`, not
the map's original tile.

**Notes (not bugs):** `PostMessage` keeps only the newest pending non-`$6x` message (it overwrites everything
queued after the last `$6x` entry), so two popups in one UI frame show only the second. `Rain_Tick` rolls
`Rand(50)` and ignores the result.

## Yellow ant

- **Drain period above 63 is capped (Verified (code)).** `YA_Tick_Normal` drains when `wYellowDrainCounter & $3F` is 0,
  so any `wYellowDrainPeriod` > 63 still drains every 64 ticks.
- **Fight outcome by kind compare (Verified (code)).** `FightYellowAnt` scores a win when the winner's kind equals `wYellowKind`.
  That byte has no colony bit, so a red-side yellow (`wYellowColony` != 0) losing to a black ant of its own kind
  with heading 0 (flags = kind<<3) counts as a win. A black yellow can't hit it: red flags have bit 7 set. Kill counters
  also assume the yellow is black (wins always bump `wRedKilled`).

## Full Game

**`wYardSectionCellsLast` only keeps the red count.** **Verified (code).** `Yard_SectionSim` stores
`wBlackCells` and then `wRedCells` to the same word; the first test after it is dead (every path reaches the
store).

## Home

- **Fast mouse speed can flip a delta's sign (Verified (code)).** `RotateMouseSpeedBits` doubles a
  sign+magnitude delta with `asl` and re-ORs the sign; a magnitude of $40 or more shifts into bit 7, so a fast
  rightward/downward flick at x2/x4 reads as movement the other way.
- **NMI VRAM job $24 never clears itself (Verified (code)).** Unlike every other job it leaves `wNmiVramJob` set, so its
  $200-byte MVN copy repeats each frame until another job replaces it. Only the iris wipe starts it; harmless.
- **Status "Fights Won" shows the black loss share (Verified (code)).** `GM_Status_Init` prints
  `wStatBlackKilled / (wStatBlackKilled + wStatRedKilled)`, and `FightWinner` (and yellow deaths) bump the
  LOSER's counter, so a winning colony reads low.
- **Sound test prints signs backwards (Verified (code)).** `PrintSigned16` adds `-` to positive values and prints
  negatives as bare magnitudes.
- **Slot loads check only part of the record (Verified (code)).** `LoadGameFromSlot` never range-checks hours or
  the scenario byte, and a failed check leaves the clock half overwritten.
- **Dead code.** `RunMenu` has two unreachable `bra` instructions; `NmiVramJob0B` clears `wNmiVramJob` twice.
  The mouse BIOS credit strings in `home/mouse.asm` are never read.
  `GM_CloseUp_Init` compares `wYellowKind` with $60 and ignores the result; `main_menu`, `game_over` have
  more unreachable `bra`s.

## Home: views

- **"Summarize?" ignores the answer (Verified (code)).** When a Full Game save is too big, `GameMenu_Save`
  ($00:9E1B) asks "Save data is too big. Summarize?" but only loops on cancel; Yes and No both go on to
  `Far_SaveWriteYard2` (the summarized save). The choice in `wMenuCursor` is never read.
- **Right-clicking a nest entrance keeps the old click command (?).** In `BlackNest_HandleClick` /
  `RedNest_HandleClick`, an empty cell of terrain $2E or $5D returns without writing `wClickCommand`, so
  the previous click's command stays.
- **Dead code.** Unreachable `bra` in `MapView_ClickJump`, `GM_House` and `House_CancelOrExit` (with a dead
  `wMenuSelection` reset); `rts` after the loop in `CopyStringToBuffer`. Unreferenced fragments: a palette
  colour push and `VMAIN=$81` and an 8x8 multiply in `home/video.asm`; a CellIndexScent copy in
  `home/overview.asm`; two text helpers and 24 code bytes after `HexDigits` in `home/text.asm`.

## UI: actors

- **Mating-flight wing draw falls into the bob routine (Verified (code)).** `DrawActorSpriteFlicker` has no
  `rts` and runs on into `ActorBobSin` with whatever A and Y `DrawActorSprite` left, so the $18/$19 ants'
  bob phase gets an extra garbage step each frame (jittery bob (?)).
- **Spider actor keeps running the frame it resets (Verified (code)).** `ActorProc_1E_Spider_State2` sets
  state 0 when the spider goes inactive but doesn't return; if `wSpiderState` is 5 that frame, the `inc`
  lands on state 1, skipping the wait for `wSpiderActive`.
- **Unused kind $14 draws itself twice per frame (Verified (code)).** The handler calls its draw before the
  state jump and every state draws again.
- **Dead code.** Unreachable `bra` in `ActorProc_01_CutsceneSkip`; dead `lda wMowerDir` in
  `ActorProc_48_MowerCloseUp`; 16 unreferenced bytes after `ActorProc_17_Firefly`.
## UI

- **Tutorial step $23 never waits (Verified (code)).** Its check in `engine/ui/tutorial.asm` lost its
  `lda wMainMode`: the `and #$FF / cmp #$25` sits after an `rtl` and the table points past it, so "Select the
  third icon..." is followed at once by the next step.
- **Tutorial step $24 compares with a stale mark (Verified (code)).** `TutorialCheck_24` waits for forager+digger ratios to
  differ from `wTutorialMark`, but the ratio snapshot is taken by step $25's message, after the check; at
  step $24 the mark still holds step $1A's yellow x+y (no step between writes it), so the step passes almost at once.
- **Bitmap mode 3 has no line or rectangle (Verified (code)).** `DrawLine` and `FillRect` dispatch on
  `wBitmapMode` through 3-entry tables; in mode 3 they would jump through the following code bytes. Nothing
  calls them in mode 3.
- **Dead code.** `$04:97BD-$98E7` in `bitmap.asm` (vertical lines and rectangle outlines for modes 0-2) is
  never called; `DecompressZeroRLE` has an unreachable `bra`; `TutorialCheck_2F`/`_34` end in unreachable
  `lda #0 / rtl`.
