; sfx_cursor (song $26)  ROM $08:F205, 34 bytes. slot $2C: menu cursor move
sfx_cursor:
	.word sfx_cursor_end - sfx_cursor_hdr
sfx_cursor_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_cursor_010 - sfx_cursor_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_cursor_010:
	tempo 255
	player_vol 255
	volume 127, 127
	transpose 0
	vol_env 2
	instrument 13
	note F7, 2
	note A7, 4
	end
sfx_cursor_end:
