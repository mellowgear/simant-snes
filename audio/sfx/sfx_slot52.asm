; sfx_slot52 (song $37)  ROM $08:F3BD, 60 bytes. slot $52; not heard
sfx_slot52:
	.word sfx_slot52_end - sfx_slot52_hdr
sfx_slot52_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot52_010 - sfx_slot52_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot52_010:
	tempo 215
	player_vol 255
	transpose -20
	volume 127, 127
	instrument 16
	portamento 16, G5, C5
	portamento 16, F5, A4
	portamento 16, G4, C5
	portamento 16, B4, A5
	portamento 16, F4, C5
	portamento 16, G4, A4
	portamento 16, D4, C5
	portamento 16, C4, A5
	end
sfx_slot52_end:
