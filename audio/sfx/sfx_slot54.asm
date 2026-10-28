; sfx_slot54 (song $3B)  ROM $08:F262, 32 bytes. slot $54; heard once in the full game
sfx_slot54:
	.word sfx_slot54_end - sfx_slot54_hdr
sfx_slot54_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot54_010 - sfx_slot54_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot54_010:
	tempo 215
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 15
	note C5, 3
	note C6, 1
	end
sfx_slot54_end:
