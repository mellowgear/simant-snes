; constants/creature_constants.asm -- creature tables, states, kinds, flags, headings.

; Table sizes (5 parallel byte arrays each; see ram/wram7f.asm)
NUM_SURFACE_SLOTS    = 1000
NUM_NEST_SLOTS       = 500
CREATURE_NUM_FIELDS  = 5

; Flags byte (wSurfaceFlags etc.; 0 = empty slot; also the occupancy byte)
CRF_RED_F            = 7       ; bit 7: colony (1 = red)
CRF_RED              = $80
CRF_KIND_MASK        = $78     ; bits 3-6: kind
CRF_KIND_SHIFT       = 3
CRF_HEADING_MASK     = $07     ; bits 0-2: heading
OCC_YELLOW_ANT       = $FE     ; occupancy $FE/$FF = yellow ant

; Kinds: (flags & $7F) >> 3. Caste names partly guessed.
KIND_EGG             = 0
KIND_EGG_CARRY       = 1       ; nest nurse (state 1) carrying an egg; = YA_KIND_EGG_CARRY>>3 (seen in b3_x_home, b2_wait)
KIND_WORKER          = 2
KIND_WORKER_FOOD     = 3       ; worker carrying food (kind+1 on pickup)
KIND_MALE            = 4       ; breeder; male by elimination (k8 is female)
KIND_WORKER_EXCITED  = 5       ; k2+3
KIND_SOLDIER         = 6
KIND_SOLDIER_FOOD    = 7
KIND_FEMALE          = 8       ; breeder; = YA_KIND_FEMALE>>3, and rebirth (new queen) takes one
KIND_SOLDIER_EXCITED = 9       ; k6+3
KIND_QUEEN_HEAD      = 12
KIND_QUEEN_TAIL      = 13
KIND_FIGHT_CLOUD     = 14
KIND_CARRY_BIT       = 1       ; kind | 1 = carrying food (2->3, 6->7)
KIND_EXCITED_ADD     = 3

; Headings (dx/dy tables $02:8065 / $02:8077)
HEADING_N  = 0
HEADING_NE = 1
HEADING_E  = 2
HEADING_SE = 3
HEADING_S  = 4
HEADING_SW = 5
HEADING_W  = 6
HEADING_NW = 7
NUM_HEADINGS = 8

; Surface states (handler table $02:AD53, 20 entries)
CRSTATE_FORAGE        = 0
CRSTATE_GO_HOME       = 1
CRSTATE_FOLLOW_TRAIL  = 2
CRSTATE_CARRY_FOOD    = 3
CRSTATE_GO_HOME_2     = 4      ; same handler as 1 (dig activity in the nest)
CRSTATE_SCATTER       = 5
CRSTATE_COMMANDED     = 6      ; recruited
CRSTATE_RAID          = 7
CRSTATE_EGG           = 8
CRSTATE_QUEEN         = 9
CRSTATE_FIGHT         = 10
CRSTATE_FORAGE_ALIAS  = 11
CRSTATE_NEST_WANDER   = 12
CRSTATE_PAUSE         = 13
CRSTATE_BREEDER       = 14
CRSTATE_BREEDER_READY = 15
CRSTATE_MATING_FLIGHT = 16
CRSTATE_INVALID_17    = 17     ; nest-only; error trap on surface
CRSTATE_INVALID_18    = 18
CRSTATE_RED_LEADER    = 19
NUM_SURFACE_STATES    = 20

; Nest states (black $02:C991, red $02:E047, 18 entries); same numbering where shared
NEST_ST_WANDER   = 0
NEST_ST_NURSE    = 1           ; hatched workers start here; its count drives wNurseRatio
NEST_ST_EXIT     = 2           ; default: climb exit gradient (also 5,7,11,12,15,16)
NEST_ST_CARRY    = 3
NEST_ST_DIG      = 4
NEST_ST_COMMANDED = 6
NEST_ST_EGG      = 8
NEST_ST_QUEEN    = 9
NEST_ST_FIGHT    = 10
NEST_ST_REST     = 13
NEST_ST_BREEDER  = 14
NEST_ST_DROWNING = 17
NUM_NEST_STATES  = 18

; Scent budgets (aux byte)
AUX_LEAVE_NEST   = 120
AUX_FOOD_PICKUP  = 200

; Corpse ring
NUM_CORPSES      = 100
