; sfx_set4_slot3c (song $3D)  ROM $08:F423, 40 bytes. set 4 slot $3C; not heard
sfx_set4_slot3c:
	.word sfx_set4_slot3c_end - sfx_set4_slot3c_hdr
sfx_set4_slot3c_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_set4_slot3c_010 - sfx_set4_slot3c_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_set4_slot3c_010:
	tempo 255
	player_vol 255
	instrument 3
	fine_tune 210
	vol_env 2
	noise 128
	volume 0, 0
	vol_slide 10, 127, 127
	note G2, 10
	noise 0
	end
sfx_set4_slot3c_end:
