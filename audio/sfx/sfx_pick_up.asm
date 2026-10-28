; sfx_pick_up (song $1F)  ROM $08:F020, 32 bytes. slot $24, port 3 (frequent while moving the ant on the surface); rising portamento G9->C10
sfx_pick_up:
	.word sfx_pick_up_end - sfx_pick_up_hdr
sfx_pick_up_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_pick_up_010 - sfx_pick_up_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_pick_up_010:
	tempo 255
	player_vol 255
	volume 127, 127
	instrument 2
	vol_env 2
	portamento 6, G9, C10
	end
sfx_pick_up_end:
