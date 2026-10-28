.include "includes.asm"

; Bank $00 (home): reset, the NMI task switcher, PPU/DMA helpers, sound calls, menus, message popups,
; the game mode dispatcher (GameModeTable) and most front-end screens. Started from da65 output (wave 1);
; since wave 2 these files are hand-edited (the generator is retired) and split by subject.
.segment "HOME"
.include "home/symbols.asm"
.include "home/init.asm"
.include "home/nmi.asm"
.include "home/video.asm"
.include "home/audio.asm"
.include "home/wipe.asm"
.include "home/menu.asm"
.include "home/main_loop.asm"
.include "home/main_menu.asm"
.include "home/play_views.asm"
.include "home/encyclopedia.asm"
.include "home/game_over.asm"
.include "home/sound_test.asm"
.include "engine/movie/cutscenes.asm"
.include "home/wait.asm"
.include "home/view_setup.asm"
.include "home/ppu.asm"
.include "home/text.asm"
.include "home/control_panel.asm"
.include "home/evaluation.asm"
.include "home/scenario_select.asm"
.include "home/house.asm"
.include "home/messages.asm"
.include "home/mouse.asm"
.include "home/overview.asm"
	; $00:EBD6-$00:FFBF: never referenced. Mostly the development tool's fill pattern ($AA/$EA-style bytes);
	; $00:EF40-$00:FEFF holds a checkerboard of $08/$09 (and $28/$29) byte pairs, apparently a leftover
	; tile map. Kept verbatim.
	.incbin "data/unused/filler_00EBD6.bin"

.segment "HEADER"
.include "home/header.asm"
