; sfx_slot48 (song $2F)  ROM $08:F172, 30 bytes. slot $48 of sets 9/10; called from $04:C1E7; not heard
sfx_slot48:
	.word sfx_slot48_end - sfx_slot48_hdr
sfx_slot48_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word sfx_slot48_010 - sfx_slot48_hdr	; track 7 (voice 7)
sfx_slot48_010:
	tempo 120
	player_vol 255
	volume 127, 127
	instrument 25
	note D7, 3
	note F7, 32
	end
sfx_slot48_end:
