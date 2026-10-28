; sfx_set5_slot40 (song $39)  ROM $08:F1B2, 30 bytes. set 5 slot $40; not heard
sfx_set5_slot40:
	.word sfx_set5_slot40_end - sfx_set5_slot40_hdr
sfx_set5_slot40_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word sfx_set5_slot40_010 - sfx_set5_slot40_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word sfx_set5_slot40_010 - sfx_set5_slot40_hdr	; track 7 (voice 7)
sfx_set5_slot40_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 26
	note C7, 20
	end
sfx_set5_slot40_end:
