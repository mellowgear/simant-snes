; sfx_full_game_ambient (song $21)  ROM $08:F08E, 44 bytes. slot $42 of sets 9/10, port 2 from $03:E77A, constantly during the full game
sfx_full_game_ambient:
	.word sfx_full_game_ambient_end - sfx_full_game_ambient_hdr
sfx_full_game_ambient_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word sfx_full_game_ambient_010 - sfx_full_game_ambient_hdr	; track 4 (voice 4)
	.word sfx_full_game_ambient_010 - sfx_full_game_ambient_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_full_game_ambient_010:
	tempo 180
	player_vol 143
	transpose -4
	volume 87, 87
	instrument 12
sfx_full_game_ambient_01B:
	note F7, 4
	note Gs7, 4
	note D7, 4
	note F7, 4
	note C7, 4
	note D7, 4
	note E7, 4
	jump sfx_full_game_ambient_01B
sfx_full_game_ambient_end:
