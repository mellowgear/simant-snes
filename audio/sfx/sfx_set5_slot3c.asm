; sfx_set5_slot3c (song $38)  ROM $08:F192, 30 bytes. set 5 slot $3C; not heard
sfx_set5_slot3c:
	.word sfx_set5_slot3c_end - sfx_set5_slot3c_hdr
sfx_set5_slot3c_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word sfx_set5_slot3c_010 - sfx_set5_slot3c_hdr	; track 7 (voice 7)
sfx_set5_slot3c_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 25
	note F6, 60
	end
sfx_set5_slot3c_end:
