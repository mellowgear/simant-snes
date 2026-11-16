# Architecture

How the game is put together: where things live, how a frame runs, and how the sim is scheduled.
Hardware: LoROM, SlowROM, 1 MB (32 banks of 32 KB), 32 KB battery SRAM. See `layout.cfg`.


## ROM banks

| Bank | Contents | Source |
|---|---|---|
| $00 | Home: reset, NMI/task switcher, front-end game modes, PPU/DMA/fade helpers, LZ decompressor, header | `home.asm`, `home/*.asm` |
| $01 | Data tables read by code (strings, menu item lists, HDMA tables) | `data/bank01.asm` |
| $02 | Sim core: `SimThread`, `SimTick`, creatures, colonies, RNG, far stubs at $02:8000 | `engine/bank02.asm`, `engine/sim/` |
| $03 | Yellow ant, hazards (spider, ant lions, caterpillar, yard/human/mower), scent, LZSS, Full Game sections and save | `engine/bank03.asm` |
| $04 | Tutorial script, bitmap and text drawing, UI actors (sprites), surface-map tables | `engine/bank04.asm`, `engine/ui/` |
| $05-$06 | Encyclopedia pictures; 1bpp text font at $06:E600 | `main.asm` |
| $07 | Palettes, panel/menu/house tilemaps | `data/palettes/`, `gfx/tilemaps/` |
| $08 | 65816 sound loader ($08:8000-$82FD), then sound tables and songs | `engine/bank08.asm`, `audio.asm` |
| $09-$0B | BRR samples; SPC700 driver block at $0B:F000 | `audio.asm`, see [spc_driver.md](spc_driver.md) |
| $0C-$0F | Surface maps (128x64 metatiles each) | `data/maps/surface_maps.asm` |
| $10-$1F | Compressed graphics: tilesets, sprites, menus, panels, cutscenes; spider frames in $1F | `main.asm`, `gfx/` |

Leftover junk ranges are kept as `data/unused/filler_*.bin`. File formats: [formats.md](formats.md).


## RAM

| Range | Use |
|---|---|
| $7E:0000-$00FF | Kernel page (D=$0000): `wCurrentTask`, `wTaskCount`, `wTaskSavedSP`, `wTaskSlice*`, `wSimSpeed`, `wTaskActive`, `wPauseRequest` |
| $7E:0100-$01FF | UI page (D=$0100): `wMainMode` ($010B), pad/mouse, scroll shadows, `wNmiVramJob`, `wRandomSeed`, `wActorsEnd` |
| $7E:0200-$02FF | Sim page (D=$0200): spider, human/mower, yellow ant, game flags (`wGameMode`), `wSimTaskState` |
| $7E:03FF/04FF/05FF | Task stacks, slot 0/1/2 (see below) |
| $7E:0600-$0AFF | UI actor records (`wActorSlots`, cursor = slot 0; the top overlaps $0A00 (?)) |
| $7E:0A00 | Sound set image built by `SoundEntry_LoadSet` (DP=$0A00) |
| $7E:0C00 / 0D00 / 0F20 / 0FE0 | VRAM write list / OAM shadow ($220) / palette queue / message ring (32) |
| $7E:1000 | Close-up BG tilemap buffer (16x12 words) |
| $7E:2000-$7FFF | `wGfxBuffer1-3`: decompression and bitmap buffers |
| $7F:0000-$BFFF | Map layers: surface occupancy and terrain, nest occupancy/terrain/exit gradient, scent |
| $7F:C000-$E70F | Creature tables: surface (1000 slots), black nest (500), red nest (500), 5 parallel byte arrays |
| $7F:E710-$FBFF | Sim globals, stats, hazards, yellow ant, Full Game grids, level parameters |
| $70:0000-$7FAF | SRAM: Full Game save image (`sFullGameSave`) |
| $70:7FB0-$7FFF | SRAM: "TOMCAT SYSTEM" signature, four scenario slots |

Names: `ram/wram.asm`, `ram/wram7f.asm`, `ram/sram.asm`, `ram/aram.asm` (SPC side).

### Direct page and data bank

Each thread keeps its own D, so the same `$xx` operand means different RAM. `macros/ram.asm` has helpers:

| Code | D | DBR | Helper |
|---|---|---|---|
| NMI tail, task switcher, `CreateTask` | $0000 | $00 | `DP0()` |
| `MainLoop`, game modes, NMI body, actors | $0100 | $00 ($04 in actor handlers) | `UIDP()` |
| `SimThread` and banks $02/$03 | $0200 | $7F | `SIMDP()`, `ABS16()` |
| Sound loader (bank $08) | $0A00 | | `SNDDP()` |

$7E:0000-$1FFF is mirrored at $0000 in banks $00-$3F, so `LOWRAM()` gives a long operand into it.


## Boot

1. `Reset` (`home/init.asm`): native mode, DMA/HDMA off, clear $0000-$1FFF, SP=$03FF.
2. `ResetMain` (`home/main_loop.asm`): `CreateTask` for `MainLoop` (slot 1), `InitGameState` (`home/wait.asm`: sound on, menu defaults, PPU, SRAM check), NMI on.
3. `IdleForever` spins. The first NMI saves its SP as slot 0 and switches away; slot 0 is never picked again.
4. `MainLoop` starts at mode $00 (Maxis logo).


## NMI and the task switcher

`NMI` (`home/nmi.asm`) runs in this order each vblank:

1. OAM DMA, $220 bytes from $0D00.
2. The pending `wNmiVramJob` (see [video.md](video.md)).
3. Yellow-ant gfx rows (even frames) or one spider gfx chunk (odd frames).
4. VRAM write list (`NmiFlushVramList`), palette queue (`FlushPaletteQueue`), scroll registers, sprite reset.
5. `UpdateActors` (`engine/ui/actors.asm`): every UI actor's handler.
6. `NmiCheckPause` (Start sets `wPauseRequest`, pad only), then the 60 Hz clock (`wClockFrames`/`wClockSeconds`).
7. Task switch: save SP in `wTaskSavedSP`, pick the next active slot whose slice counter has run out, RTI into it.

| Slot | `wCurrentTask` (Y) | Task | D | Stack |
|---|---|---|---|---|
| 0 | 0 | Reset code, never resumed | $0000 | $03FF |
| 1 | 2 | `MainLoop` (UI / front end) | $0100 | $04FF |
| 2 | 4 | `SimThread` (`engine/sim/thread.asm`) | $0200 | $05FF |

The code's comments count slots as Y (task*2), so "slot 4" / "task 4" means the sim thread.
`CreateTask` builds a fake interrupt frame on the new stack (entry, D = slot*$100) and adds 2 to `wTaskCount`;
the first NMI that picks the slot "returns" into the entry. `MapView_StartSimTask` (`home/play_views.asm`)
adds the sim thread when a level starts, left inactive; the play loops set `wTaskActive+4` to run it.
With both tasks running, the NMI alternates them; each one is preempted mid-code, not at a yield.


## Game modes

`MainLoop` calls `GameModeTable[wMainMode]` forever; a handler moves on by writing `wMainMode`.
`_Init` modes load a screen with NMI off, the next mode is its loop.

| Modes | Screen | File |
|---|---|---|
| $00-$03 | Maxis logo, title | `engine/movie/cutscenes.asm` |
| $04-$15 | Opening story (attract loop back to $00) | `engine/movie/cutscenes.asm` |
| $16 | Main menu (incl. hidden L+R debug menu) | `home/main_menu.asm` |
| $17-$18 | Scenario select | `home/scenario_select.asm` |
| $19-$1A | New game, build map / start level | `home/play_views.asm` |
| $1B-$1C | Overview map (surface or nest) | `home/view_setup.asm`, `home/play_views.asm` |
| $1D-$1E | Surface close-up | same |
| $1F-$20 / $21-$22 | Black / red nest close-up | same |
| $23 | Game over | `home/game_over.asm` |
| $24-$25 / $26-$27 | Behavior / Caste control panel | `home/control_panel.asm` |
| $28-$29 | House (yard map, graphs) | `home/house.asm` |
| $2A-$2B / $2C-$2D | History graphs / Status | `home/evaluation.asm` |
| $2E-$2F | Ant Encyclopedia | `home/encyclopedia.asm` |
| $30-$35 | Scenario won (mating flight) | `engine/movie/cutscenes.asm` |
| $36-$3B | Full Game ending | same |
| $3C-$3D | Lose | same |
| $3E-$43 | Autumn, credits, The End (hangs) | same |
| $44 | Hidden sound test | `home/sound_test.asm` |

End-of-game checks run from the play loops through `CheckGameOver` / `FullGameHandler` (`home/game_over.asm`),
keyed on `wGameMode` (tutorial 0, scenario, Full Game 2). Messages and popups: `home/messages.asm`, [text.md](text.md).


## Sim tick

`SimThread` loops: clear its NMI count ($02B9), run one `SimTick`, spin until the count reaches 7.
The NMI bumps it only when it interrupts the sim task (slot 2), so a tick costs at least 7 sim time slices
(about 7 x the number of active tasks in frames); a tick slower than that starts the next one at once.
If `wSimTaskState` is set it parks instead (2 = parked, used by Save Game).

`SimTick` (`engine/sim/tick.asm`):

| Step | When |
|---|---|
| `wSimTick` += 1 (wraps after $1000), `wTotalTicks` += 1 | every tick |
| `ColonyEnergyTick` (energy drain, food refill) | tick & $3F = 0 |
| `SimScheduler` | tick & $1F = 0 |
| `Hazards_YardTick`, `Rain_Tick`, `Antlion_TickAll`, `Spider_Tick` | every tick |
| `Caterpillar_Tick` | even ticks |
| `ColonyTick_All`, `ResetStateCounts`, `Surf_RunAll`, `NestB_RunAll`, `NestC_RunAll` | every tick |
| `YA_Tick`, `TallyStateGroups`, `YA_CommandStep` | every tick |
| `TutorialTimerTick` (tutorial only), `TutorialSimTick` (hint tickers) | every tick |

`SimScheduler` phase = (tick >> 5) & 3:

| Phase | Work |
|---|---|
| 0 | `CompactSurface`, `CountPopulations`, `Yard_RecordHistory` |
| 1 | `CompactNestB`, black nest entrance scent, decay, trail halving |
| 2 | `CountPopulations`, `Yard_RecordHistory` |
| 3 | `CompactNestC`, red nest scent upkeep |

So each phase comes round every 128 ticks. Sim rules: [sim.md](sim.md).


## RNGs

| RNG | State | Routines | Used by |
|---|---|---|---|
| Sim | `wRandState` ($7F:E710), 4 words, additive lagged Fibonacci (lag 4) | `Rand_Step`, `Rand_HW`, `Rand_Min2` (`engine/sim/math.asm`) | sim thread |
| UI | `wRandomSeed` ($7E:012A); lo = lo*5+1, hi = LFSR-ish shift | `Random` (`engine/ui/actor_util.asm`) | actors, cutscenes |

They never share state.


## Speed and pause

| Setting | Effect |
|---|---|
| Options > Speed 1-3 (Fast/Medium/Slow) | `wSimSpeed` (= `wTaskSliceReload`+4) and its counter; `wTaskCount` = 6 |
| Options > Speed 4 (Paused), or Start | `wTaskCount` = 4: the sim slot drops out of the round robin; `StopTicker` |

`wSimSpeed` is the slice reload of the Y=4 slot, which `CreateTask` gives to `SimThread` (`play_views.asm`), so
Speed slows the sim only; MainLoop keeps a 1-frame slice. Actors also step only on sim frames. Pause toggle: `play_views.asm` (SFX $30, clears `wPauseRequest`).
Menus and message popups also pause the sim while they show. The sim keeps running in the control panels.
