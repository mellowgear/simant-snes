; constants/map_constants.asm -- map sizes, terrain codes, scent layers, levels, modes.

SURFACE_WIDTH    = 128
SURFACE_HEIGHT   = 64
NEST_WIDTH       = 64
NEST_HEIGHT      = 64
SCENT_WIDTH      = 64          ; one cell = 2x2 tiles
SCENT_HEIGHT     = 32
TILE_PIXELS      = 16

; Surface terrain (wSurfaceTerrain)
TERRAIN_SAND          = $00    ; $00-$0F open ground
TERRAIN_CORPSE_BLACK  = $10    ; $10-$13 (HANDLERS PlaceCorpse; terrain notes said "mound")
TERRAIN_CORPSE_RED    = $14    ; $14-$17
TERRAIN_MOUND         = $18    ; $18-$1F 3x3 ring round a nest entrance hole (b1_f1: tiles 7-9,31-33 and 122-124,31-33)
TERRAIN_OUTLET        = $20    ; electric outlet (house): yellow ant dies
TERRAIN_PLANT         = $21    ; grass clump; L4 walls; L5 road band (walkable)
TERRAIN_RAIN_MAX      = $22    ; rain acts where terrain < this
TERRAIN_ANTLION_RING  = $30    ; $30-$37 pit ring, $38+size pit centre
TERRAIN_ANTLION_PIT   = $38
TERRAIN_ANTLION_GONE  = $3F
TERRAIN_FOOD          = $48    ; $48-$4B food pile 1-4 units
TERRAIN_FOOD_FULL     = $4B
TERRAIN_FOOD_MASK     = $F8
TERRAIN_ENTRANCE      = $50    ; nest hole
TERRAIN_PEBBLE        = $51    ; >= $51 not enterable
TERRAIN_CATERPILLAR   = $68    ; $68-$6F caterpillar body
TERRAIN_SNAIL         = $70    ; $70-$73
TERRAIN_RAINDROP      = $74    ; $74-$77 splash stages
TERRAIN_ROCK          = $FF    ; rock / out of bounds

; Nest terrain (wBlackNestTerrain / wRedNestTerrain)
NEST_TUNNEL           = $00    ; $00-$07
NEST_FOOD_STORE       = $10    ; $10-$13 stored-food cells (NestB_DepositFood / NestB_EatStoredFood test $10..$13)
NEST_CROSSING         = $14    ; shared tunnel cell written into BOTH nest maps by the NestB_DigCell breakthrough;
                               ; red diggers on it move to the black nest, the yellow ant swaps nest layer
NEST_WATER_MIN        = $14    ; NestSt17 counts any tile >= $14 as wet (also crossing/exit/dirt); rain floods tunnels to $4E and solid +$2F (Nest_FloodRow), YA tests >= $4E
NEST_EXIT             = $18    ; tunnel cell connected to the surface
NEST_SURFACE_STRIP    = $1C    ; $1C-$1F row 0
NEST_DIRT_EDGE        = $20    ; $20-$2D
NEST_SOLID            = $2E
EXIT_GRADIENT_TOP     = $FF

; Scent layers / overview views (wScentView)
SCENTVIEW_NONE        = 0
SCENTVIEW_BLACK_NEST  = 1
SCENTVIEW_RED_NEST    = 2
SCENTVIEW_BLACK_TRAIL = 3
SCENTVIEW_RED_TRAIL   = 4

; Yellow ant layer (wYellowLayer)
LAYER_SURFACE    = 1
LAYER_BLACK_NEST = 2
LAYER_RED_NEST   = 3

; wGameMode
GAMEMODE_TUTORIAL = 0
GAMEMODE_SCENARIO = 1
GAMEMODE_FULL     = 2

; wMapNumber: scenario level n uses map ScenarioMapTab ($00:D798)[n-1] = 6,7,5,4,1,0,3,2
NUM_SCENARIO_LEVELS = 8
MAP_YARD_FIRST    = 8          ; Full Game yard maps 8-10
MAP_ROOM_FIRST    = 11         ; Full Game rooms 11-15 (level-4 indoor set)
NUM_MAPS          = 16

; Full Game House grid (cell map table $00:817B, index x*8+y; grids word index y*8+x)
FULL_GRID_WIDTH   = 7
FULL_GRID_HEIGHT  = 7
FULL_GRID_STRIDE  = 8
FULL_GRID_CELLS   = 49
CELL_STRENGTH_MAX = 250

; wEndFlags bits
END_F_NO_LIVES = $01           ; yellow ant out of lives (YA_Die)
END_F_WIN      = $08
END_F_BLACK_LOST_CELL = $10
END_F_TUTORIAL_DONE = $20      ; set by TutorialCheck_34

; Speed (wSimSpeed)
SPEED_FAST   = 1
SPEED_NORMAL = 2
SPEED_SLOW   = 3

; Tasks (NMI switcher)
NUM_TASKS    = 4

; SRAM
SRAM_FILL             = $60
SCENARIO_SLOT_SIZE    = 16
SCENARIO_SLOT_LEVEL   = 4      ; byte offset of the level won
