; sfx_select (song $27)  ROM $08:F229, 55 bytes. slot $2E: menu confirm (A)
sfx_select:
	.word sfx_select_end - sfx_select_hdr
sfx_select_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_select_010 - sfx_select_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_select_010:
	tempo 255
	player_vol 255
	volume 127, 127
	transpose 0
	vol_env 2
	instrument 14
	call sfx_select_02E
	vol_slide 24, 0, 0
	call sfx_select_02E
	call sfx_select_02E
	call sfx_select_02E
	end
sfx_select_02E:
	note E8, 2
	note G8, 2
	note C9, 2
	note E9, 2
	ret
sfx_select_end:
