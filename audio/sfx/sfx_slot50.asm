; sfx_slot50 (song $36)  ROM $08:F387, 52 bytes. slot $50; not heard
sfx_slot50:
	.word sfx_slot50_end - sfx_slot50_hdr
sfx_slot50_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot50_010 - sfx_slot50_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot50_010:
	tempo 240
	player_vol 255
	transpose 0
	volume 127, 127
	instrument 11
	portamento 8, C6, C7
	portamento 8, A6, C7
	portamento 8, F6, C7
	portamento 8, C6, C7
	portamento 8, C6, D7
	portamento 8, C6, E7
	end
sfx_slot50_end:
