# Data formats

Maps, creature tables, scent, actors, saves and compression. Constants are in `constants/`, RAM labels in
`ram/`. Behaviour (who writes what, when) is in [sim.md](sim.md). Text encoding is in [text.md](text.md).

## Maps

All maps are byte arrays, one byte per 16x16 px tile, row-major. Index helpers: `MapIndex128` (y*128+x),
`MapIndex64` (y*64+x).

| Map | Size | Terrain | Occupancy | Exit gradient |
|---|---|---|---|---|
| Surface | 128x64 | `wSurfaceTerrain` $7F:6000 | `wSurfaceOccupancy` $7F:0000 | - |
| Black nest | 64x64 | `wBlackNestTerrain` $7F:8000 | `wBlackNestOccupancy` $7F:2000 | `wBlackNestExitGradient` $7F:A000 |
| Red nest | 64x64 | `wRedNestTerrain` $7F:9000 | `wRedNestOccupancy` $7F:3000 | `wRedNestExitGradient` $7F:B000 |

The surface's left half (x < 64) is black country, the right half red. Nest x = the surface row the ant came
in from (see `EnterNest`); nest row 0 is the strip under the surface.

### Surface terrain (`TERRAIN_*`)

| Code | Meaning |
|---|---|
| $00-$0F | open ground |
| $10-$13 / $14-$17 | black / red corpse (`PlaceCorpse`) |
| $18-$1F | mound ring round an entrance (`NestEntranceRimTiles`) |
| $20 | electric outlet (yellow ant dies) |
| $21 | plant / grass clump (walkable) |
| < $22 | rain acts here; `Cell_IsOpen` limit |
| $30-$37, $38+size, $3F | antlion pit ring, centre, gone |
| $48-$4B | food pile, 1-4 units |
| $50 | nest entrance |
| $51-$53 | pebble ($51 and up not enterable by sim ants) |
| $68-$6F | caterpillar body |
| $70-$73 | snail (by heading) |
| $74-$77 | raindrop splash stages |
| $FF | rock / out of bounds |

### Nest terrain (`NEST_*`)

| Code | Meaning |
|---|---|
| $00-$07 | tunnel |
| $10-$13 | food store, 1-4 units |
| $14 | crossing: shared tunnel cell dug into both nests (`NestB_DigCell` breakthrough, `NEST_CROSSING`) |
| $18 | exit: row-0 tunnel cell open to the surface |
| $1C-$1F | row-0 surface strip |
| $20-$2D | dirt edge, + 4-bit wall mask (1 up, 2 right, 4 down, 8 left; `NestB_UpdateCell`) |
| $2E | solid (fresh nest fill) |
| $30, $31 | pebble plug (yellow ant `Cell_PlacePebble`) |
| $4E | flooded tunnel; solid cells gain +$2F when flooded (`Nest_FloodRow`) |

Water test: drowning state uses tile >= $14, the yellow ant uses >= $4E.

### Occupancy and exit gradient

Occupancy holds the occupant's flags byte (below), 0 if empty; $FF = yellow ant, $FE = the yellow queen's
tail. Rebuilt from the tables after a load. The exit gradient is the distance to the surface: $FF on row-0
exits, $FE other top rows, dug cells max(8 neighbours)-1, 0 solid (`Nest_MarkExit`).

## Creature tables

Three tables of five parallel byte arrays, index = slot. A slot is free when flags = 0.

| Table | Slots | x | y | state | flags | aux | count |
|---|---|---|---|---|---|---|---|
| Surface | 1000 | `wSurfaceX` $7F:C000 | `wSurfaceY` | `wSurfaceState` | `wSurfaceFlags` | `wSurfaceAux` | `wSurfaceCount` |
| Black nest | 500 | `wBlackNestX` $7F:D388 | ... | | | | `wBlackNestCount` |
| Red nest | 500 | `wRedNestX` $7F:DD4C | ... | | | | `wRedNestCount` |

Holes are squeezed out by `CompactSurface` / `CompactNestB` / `CompactNestC` (order kept).

Flags (`CRF_*`): bit 7 colony (1 = red), bits 3-6 kind, bits 0-2 heading (0 N, clockwise to 7 NW;
`HeadingDX`/`HeadingDY`).

| Kind | Meaning | Kind | Meaning |
|---|---|---|---|
| 0 | egg (low bits = age) | 7 | soldier carrying food |
| 1 | nurse carrying an egg | 8 | female breeder |
| 2 | worker | 9 | excited soldier (6+3) |
| 3 | worker carrying food | 12 | queen head |
| 4 | male breeder | 13 | queen tail |
| 5 | excited worker (2+3, just dug) | 14 | fight cloud |
| 6 | soldier | | |

Kind | 1 = carrying. Aux: scent budget to lay (120 leaving the nest, 200 on picking up food), a counter, or the
winner's flags in a fight cloud. States are listed in [sim.md](sim.md#creature-states).

The yellow ant is not in a table; `wYellowKind` uses kind<<3 values (`YA_KIND_*`: $10 worker, $18 with
food, $28 with pebble, $30 soldier, $40 winged female, $60 queen, $70 fighting).

Corpses: 100-entry ring `wCorpseX/Y`; the oldest goes back to ground 0.

## Scent layers

Four 64x32 byte grids, one cell per 2x2 tiles, index (y/2)*64 + x/2. Deposits keep max(cell, value).

| Layer | Address | Decay |
|---|---|---|
| `wBlackNestScent` | $7F:4000 | -1 per cell (`Scent_DecayBlackNest`, `Scent_HalveBlackTrail`) |
| `wRedNestScent` | $7F:4800 | -1 |
| `wBlackTrailScent` | $7F:5000 | halved, < 8 -> 0 |
| `wRedTrailScent` | $7F:5800 | halved, < 8 -> 0 |

Entrance cells are reseeded to $FF (0 on a pebble). Overlay views pick a layer by `wScentView` (`SCENTVIEW_*`).

## Full Game yard

7x7 sections, strength 0-250 per colony in `wBlackStrengthGrid` $7F:EA46 / `wRedStrengthGrid` $7F:EAC6
(words, index y*8+x). Columns 0-1 and column 3 rows 0-4 are house cells. Map numbers: 8-10 yard, 11-15
rooms (`MAP_*`). Scoring in [sim.md](sim.md#full-game-sections).

## Actor records

64 sprite objects of `ACTOR_SIZE` = $14 bytes at `wActorSlots` $7E:0600. `UpdateActors` runs
`ActorHandlerTable[ACTOR_KIND]` with X = record once per frame.

| Off | Field | Meaning |
|---|---|---|
| $00 | `ACTOR_KIND` | 0 free; handler index (`ACTOR_KIND_*`, $01-$74) |
| $01 | `ACTOR_STATE` | handler's state step |
| $02 | `ACTOR_X` | word, screen x (wraps $7FF) |
| $04 | `ACTOR_Y` | word, screen y (wraps $3FF) |
| $06 | `ACTOR_HEIGHT` | shadow offset (palette-2 copy drawn down-right) |
| $07 | `ACTOR_VX` | word, 8.8 |
| $09 | `ACTOR_VY` | word, 8.8 |
| $0B | `ACTOR_TURNS` | |
| $0C | `ACTOR_TILE` | word, frame table pointer (`SpriteKindTiles[kind]`) |
| $0E | `ACTOR_FRAME` | added to the tile, or row of the frame table |
| $0F | `ACTOR_ATTR` | OAM attr >> 1: bit 7 large, 6 v-flip, 5 h-flip, 4-3 priority, 2-0 palette |
| $10 | `ACTOR_TIMER` | state countdown |
| $11 | `ACTOR_XFRAC` | x fraction (or a spawn parameter word) |
| $12 | `ACTOR_YFRAC` | y fraction |
| $13 | `ACTOR_DIR` | heading; sprite column = frame*8 + dir |

## SRAM

32 KB at $70:0000; unwritten bytes are $60.

| Address | Size | Contents |
|---|---|---|
| $70:0000 | $7FB0 | Full Game save image (`Save_WriteYard`) |
| $70:7FB0 | $10 | `"TOMCAT SYSTEM   "`, checked at boot |
| $70:7FC0 | 4 x $10 | scenario slots 1-4; byte +4 = level won |

Full Game image: built in `wGfxBuffer3` at $7E:6000 and copied over. It starts with a 5-byte signature
`DOBBY` (full world) or `DURRY` (`Save_WriteYard2`, without the trail maps), then the packed size and length
words, then the LZSS stream of $7F:5000-$EF84 (scent trail, terrain, nests, tables, sim vars) plus a copy
of the sim direct page $0200-$02AA. Checksum = sum of the words $70:0008-$7F9C. Load (`Save_LoadYard`) checks
the signature, unpacks, then rebuilds all three occupancy maps from the tables.

## LZSS

`engine/lzss.asm`: `Lzss_Compress` (binary-tree search) and `Lzss_Decompress`.

- Header: size word (nonzero, < $A000), check word (nonzero, < $7F00); bad header returns $FFFE.
- Then groups: one flag byte, read MSB first, each bit one item: 0 = literal byte, 1 = 2-byte match.
- Match bytes b0, b1: w = b0 | b1<<8; copy from out_pos - 1 - (w >> 4), length (b0 & $0F) + 3 (3-18).
  Copies may overlap. Stops when size bytes are out.
- The compressor uses a 2 KB window (?) though the offset field has 12 bits.

## Text

See [text.md](text.md).
