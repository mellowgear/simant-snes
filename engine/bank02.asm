; called from bank $00
.export SimThread: far, Far_LzssDecompressUnchecked: far, Far_ResetFullGameState: far, Far_ResetLevelState: far, Far_SaveLoadYard: far
.export Far_SaveWriteYard: far, Far_SaveWriteYard2: far
; Bank $02: simulation (tick, creature handlers, steering).






; Included in ROM order; byte-exact only in this order.
.include "engine/sim/thread.asm"
.include "engine/sim/headings.asm"
.include "engine/sim/compact.asm"
.include "engine/sim/find.asm"
.include "engine/sim/add.asm"
.include "engine/sim/nest_dig.asm"
.include "engine/sim/population.asm"
.include "engine/sim/rain.asm"
.include "engine/sim/nest_nav.asm"
.include "engine/sim/colony.asm"
.include "engine/sim/next_state.asm"
.include "engine/sim/steering.asm"
.include "engine/sim/tick.asm"
.include "engine/sim/surface.asm"
.include "engine/sim/surface_move.asm"
.include "engine/sim/fight.asm"
.include "engine/sim/nest_black.asm"
.include "engine/sim/nest_red.asm"
.include "engine/sim/math.asm"
.include "engine/sim/message.asm"
.include "engine/sim/bank02_fill.asm"
