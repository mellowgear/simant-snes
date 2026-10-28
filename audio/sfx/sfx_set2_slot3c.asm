; sfx_set2_slot3c (song $3A)  ROM $08:F1D2, 49 bytes. set 2 slot $3C; not heard
sfx_set2_slot3c:
	.word sfx_set2_slot3c_end - sfx_set2_slot3c_hdr
sfx_set2_slot3c_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word sfx_set2_slot3c_010 - sfx_set2_slot3c_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_set2_slot3c_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 19
	note C9, 6
	note C9, 20
	note C9, 5
	note C9, 100
	instrument 0
	volume 0, 0
	vol_slide 100, 39, 39
sfx_set2_slot3c_02C:
	note C8, 100
	jump sfx_set2_slot3c_02C
sfx_set2_slot3c_end:
