; constants/yellow_ant_constants.asm -- wYellowKind values, B-menu commands, death causes

YA_KIND_EGG_CARRY     = $08    ; carrying an egg/larva
YA_KIND_WORKER        = $10
YA_KIND_WORKER_FOOD   = $18
YA_KIND_WORKER_PEBBLE = $28
YA_KIND_SOLDIER       = $30
YA_KIND_SOLDIER_FOOD  = $38
YA_KIND_FEMALE        = $40    ; winged female
YA_KIND_SOLDIER_PEBBLE = $48
YA_KIND_QUEEN         = $60
YA_CARRY_BIT          = $08

YA_HUNGRY_ENERGY      = 30
YA_MAX_ENERGY         = 100
YA_STARVE_LIMIT       = 100

; wYellowMenuCommand (YA_DoMenuCommand $03:D792; menu $00:9CE6-$9D38 makes 1-5, 8, 9)
YACMD_RECRUIT_5    = 1
YACMD_RECRUIT_10   = 2
YACMD_RECRUIT_ALL  = 3
YACMD_RELEASE_HALF = 4
YACMD_RELEASE_ALL  = 5
YACMD_DIG_NEST     = 8
YACMD_LAY_EGGS     = 9
YACMD_SQUASH       = 13         ; unreachable

; YA_Die ($03:D334) causes
DEATH_BATTLE    = 0
DEATH_SPIDER    = 1
DEATH_ANTLION   = 2
DEATH_POSSESS_3 = 3             ; unreachable
DEATH_POSSESS_4 = 4             ; unreachable
DEATH_STEPPED   = 5             ; crossed on purpose: cause 5 posts $46 (stepped on), 6 posts $45 (mower)
DEATH_MOWER     = 6
DEATH_DROWNED   = 7
DEATH_STARVED   = 8
DEATH_9         = 9
DEATH_OUTLET    = 10

; Yellow ant fight (bank $04 UI)
YA_KIND_FIGHTING      = $70    ; wYellowKind while the fight cloud is shown (ActorProc_1D $04:ADBF)
FIGHT_ENERGY_COST     = 10
