; called from bank $00
.export Save_Checksum: far
; Bank $03: yellow ant, hazards (spider, ant lions, mower, humans, caterpillar, snails), Full Game section logic.


; ----------------------------------------------------------------------------
.include "engine/lzss.asm"
.include "engine/sim/level_init.asm"
.include "engine/scent/scent.asm"
.include "engine/hazards/snails.asm"
.include "engine/hazards/antlions.asm"
.include "engine/hazards/caterpillar.asm"
.include "engine/yellow_ant/cells.asm"
.include "engine/yellow_ant/carry.asm"
.include "engine/yellow_ant/cell_tests.asm"
.include "engine/yellow_ant/red_leader.asm"
.include "engine/yellow_ant/tick.asm"
.include "engine/yellow_ant/fight.asm"
.include "engine/yellow_ant/pathfind.asm"
.include "engine/yellow_ant/death.asm"
.include "engine/yellow_ant/menu.asm"
.include "engine/hazards/spider.asm"
.include "engine/hazards/yard.asm"
.include "engine/fullgame/sections.asm"
.include "engine/fullgame/save.asm"
