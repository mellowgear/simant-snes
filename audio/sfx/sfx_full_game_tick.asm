; sfx_full_game_tick (song $23)  ROM $08:F134, 30 bytes. slot $44 of sets 9/10, port 3, very frequent in the full game
sfx_full_game_tick:
	.word sfx_full_game_tick_end - sfx_full_game_tick_hdr
sfx_full_game_tick_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_full_game_tick_010 - sfx_full_game_tick_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_full_game_tick_010:
	tempo 255
	player_vol 255
	volume 127, 127
	instrument 23
	note C6, 20
	note C6, 30
	end
sfx_full_game_tick_end:
