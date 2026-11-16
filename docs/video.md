# Video

How each screen sets up the PPU, and how graphics reach VRAM. Addresses are VRAM word addresses.
Memory map and NMI order: [architecture.md](architecture.md). Graphics formats: [formats.md](formats.md).


## Common setup

Every `_Init` mode turns NMI off, forces blank (INIDISP $80) and calls:

| Routine | File | Does |
|---|---|---|
| `ResetPpuState` | `home/ppu.asm` | No actors/sprites, scroll 0, close-up map and BG3 map cleared, queues empty, TM = BG1-3+OBJ, no windows/colour math/HDMA/Mode 7, mosaic off |
| `SetBgMapAddrs` | `home/ppu.asm` | Default bases (below); screens override the char bases after it |
| `InitCutscenePpu` | `home/wait.asm` | Cutscene base: mode 1 + BG3 priority, OBJ at $4000, bitmap cleared, BG3 map $7800 = incrementing tiles from $2000 (the bitmap as a tilemap) |
| `LoadMenuScreenGfx` | `home/view_setup.asm` | Menu screens: mode 1 + BG3 priority, font, icons, window gfx, palette |
| `SetObjSizeTable` | `home/wipe.asm` | Stores OBSEL and the matching sprite sizes |

Default bases from `SetBgMapAddrs`:

| | BG1 | BG2 | BG3 | BG4 |
|---|---|---|---|---|
| Map | $7000 | $7400 | $7800 | $7C00 |
| Chars | $0000 | $3000 | $6000 | $6000 |

Sprites are at $4000 on every screen (OBSEL low bits 2). OBSEL $62 = 16/32 px, $A2 = 32/64 px, $02 = 8/16 px.
Fades: `FadeIn`/`FadeOut` and the mosaic fade (`home/video.asm`); the iris wipe between screens is window HDMA
(`StartWipeHdma`, `home/wipe.asm`: ch1 -> WH0, ch2 -> WH1).


## Per screen

| Screen (modes) | BGMODE | Chars / maps beyond defaults | OBSEL | Notes |
|---|---|---|---|---|
| Maxis logo, title ($00-$03) | $09 (1, BG3 prio) | BG2 chars $6000, BG3 $2000 | $A2 | Title glow: colour math adds BG3 (?) (CGADSUB $61) |
| Main menu, sound test ($16, $44) | $09 | via `LoadMenuScreenGfx` | $62 | Text menus `RunMenu` (`home/menu.asm`) |
| Scenario select ($17-$18) | $09 | BG2 chars $5000, BG3 $2000 | $A2 | Colour math on BG1+BG3, TM $05 / TS $10 |
| Overview map ($1B-$1C) | $01 | | $62 | Map drawn into the bitmap one strip a frame (`DrawOverviewStrip` in `home/mouse.asm`, NMI off); cell colours from `home/overview.asm`; frame actors $03-$05 |
| Surface close-up ($1D-$1E) | $39 (1, BG3 prio, 16x16 tiles on BG1-2) | | $62 | Per map: three LZSS terrain chunks via $7E:2000/4000/6000; BG map built in $7E:1000 (`DrawCloseUpTilemap`, `home/overview.asm`) |
| Black / red nest ($1F-$22) | $39 | `LoadCloseUpViewGfx` | $62 | Shade layer and base+object layer on alternate frames |
| Control panels ($24-$27) | $09 | | $62 | Panel tilemaps in bank $07 |
| House ($28-$29) | $01 | BG2 chars $6000 (house), BG3 $2000 (?) | $02 | BG1 = house picture + yard bitmap at $2000; TM $17/$15 by view; mosaic fade in |
| History graphs ($2A-$2B) | $01 | BG2 chars $5000 | $62 | Graphs drawn in the BG1 bitmap |
| Status ($2C-$2D) | $09 | | | |
| Encyclopedia ($2E-$2F) | $01 | BG2 $5000, BG3 $2000 | $62 | Pictures from banks $05-$06 |
| Story, cutscenes ($04-$15, $30-$3F) | $09 via `InitCutscenePpu` | | $A2 | Captions in the bitmap; mosaic fades; see Mode 7 below |
| Yard flight, wing zoom ($0E-$0F, $12-$13) | $07 | | | Mode 7 |
| Scenario won ($30-$33) | $07 | | | Mode 7 ground; $32 adds HDMA |
| Full Game ending flames ($38) | | | | Colour math, TM $07 / TS $10 |
| Credits ($40-$41) | $07 | | $A2 | 24 pages drawn into the Mode 7 bitmap |
| The End ($42-$43) | | BG3 chars $6000, BG1 map $7200 | | Forest blended in/out by toggling TS |


## Bitmap screens

`engine/ui/bitmap.asm` draws into $7E:2000 laid out as tiles (`wBitmapMode`: 0 2bpp, 1 4bpp, 2 8bpp,
3 Mode 7 linear, one pixel per VRAM high byte). Text goes in with `PrintWrappedText` / `DrawChar`
(`engine/ui/text.asm`, 1bpp font at $06:E600); see [text.md](text.md). The buffer is then uploaded by a VRAM job
or a DMA during forced blank.


## Mode 7

| Use | Setup | Animated by |
|---|---|---|
| Yard flight ($0E) | M7SEL $80 | zoom actor $57; `wRatioC` -6 a frame ($0F) |
| Wing picture ($12) | bitmap mode 3, M7SEL $80 | actor $64; `wMode7Angle` +1 a frame ($13) |
| Scenario won ($30-$31) | M7SEL $80 | `wRatioC` +6 a frame |
| Mating flight ($32-$33) | `WinMatingFlightGfx`, M7SEL $00 | `SetupMatingFlightHdma`; M7Y moves 1 px a frame |
| Credits ($40-$41) | bitmap mode 3 | camera actors $6B-$71 (one per page group) |

Matrix helpers in `home/video.asm`: rotate+scale, scale only (`Mode7_SetZoomTilted` sets M7SEL $02),
`Mode7_SetScrollX/Y`, `Mode7_SetZoom`. Actor $62 recomputes the matrix every frame.


## HDMA

| Effect | Channels / targets | Where |
|---|---|---|
| Iris wipe | ch1 WH0, ch2 WH1 (indirect, edge rows in `wGfxBuffer1`+$200/$300) | `StartWipeHdma` |
| Mating flight perspective + sky | ch1-3: M7A, M7D (write twice), COLDATA; tables in bank $01 | `SetupMatingFlightHdma` (cutscenes.asm) |
| Wave on BG2HOFS | ch1, indirect | actor $3C, never spawned |


## Sprites

UI actors are records at $7E:0600 (`ACTOR_*` fields, `constants/actor_constants.asm`); slot 0 is the cursor.

1. `SpawnActor` (`engine/ui/actors.asm`) takes a free slot for an `ACTOR_KIND_*`.
2. Each NMI, `UpdateActors` runs `ActorHandlerTable[kind]` for every live record (D=$0100, DB=$04);
   handlers live in `engine/ui/actor_procs_1-3.asm`.
3. A handler sets `wSpriteX/Y/Tile/Attr` (often from per-direction frame tables) and calls `DrawActorSprite`.
4. `PutOamSprite` (`engine/ui/actor_util.asm`) writes one entry into the OAM shadow at $0D00, minus
   `wSpriteScrollX/Y`, skipping off-screen sprites; an optional palette-2 shadow copy goes to `wOamShadowCursor`.
5. Next NMI DMAs the shadow ($220 bytes) to OAM.

Sim creatures are not actors: the close-up shows them through the object BG layer. Actors that follow the sim
(spider $1E, yellow ant) stream their frames: yellow ant 4 rows to $4C00-$4F00 on even frames,
spider one $200-byte chunk from bank $1F to $4800+ on odd frames.


## VRAM scheduling

| Path | Producer | Flushed by |
|---|---|---|
| VRAM write list $7E:0C00: runs of (addr, words..., $FFFF) | `QueueText01` etc. (`home/text.asm`) | `NmiFlushVramList` |
| Palette queue $7E:0F20: (CGADD, lo, hi) triples | `QueuePaletteRow` (`home/video.asm`) | `FlushPaletteQueue` |
| One VRAM job per frame, `wNmiVramJob` | play loops, popups | `NmiDispatchVramJob` (`home/nmi.asm`) |
| Bulk loads | `_Init` modes, `Decompress` then DMA | during forced blank |

VRAM jobs (`NmiVramJobTable`, 37 entries):

| Job | Upload |
|---|---|
| $01-$08 | one $800 block of $7E:3000-$6FFF to $0800-$2400 |
| $09 / $0A / $0B | close-up base / object map ($7E:1000 / 1400) to $7000 / $7400, or both |
| $0C | shade map $7E:1800 to $7800 |
| $0D | overview map $7E:1400 to $7480 |
| $0E-$15, $16-$1D | chains: eight $800 blocks over eight frames |
| $1E | $7E:1000 to $7000, $800 |
| $1F / $20 | event popup gfx to $4800 / its palette |
| $21-$23 | chain: three blocks to $5000-$5800 |
| $24 | not a DMA: copies $7E:2000-$21FF to $2200 (iris wipe); never clears itself, repeats each frame (harmless) |

Close-up loops alternate jobs every frame: surface $09/$0A, nests $0C/$0B. `WaitNmiVramJobDone` (`home/video.asm`) waits for 0.
