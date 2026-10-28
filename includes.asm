.setcpu "65816"
.feature org_per_seg

; RAM map and constants (equates only; emit no bytes)
.include "macros/ram.asm"
.include "constants/hardware.inc"
.include "constants/creature_constants.asm"
.include "constants/map_constants.asm"
.include "constants/hazard_constants.asm"
.include "constants/yellow_ant_constants.asm"
.include "constants/message_constants.asm"
.include "constants/sound_constants.asm"
.include "constants/actor_constants.asm"
.include "ram/wram.asm"
.include "ram/wram7f.asm"
.include "ram/sram.asm"
.include "ram/aram.asm"

; Text encoding and macros (text/, data/text/)
.include "constants/charmap.asm"
.include "macros/text.asm"
.include "macros/data.asm"
.include "text/symbols.inc"
