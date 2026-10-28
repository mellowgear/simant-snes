; sfx_slot34 (song $2A)  ROM $08:F2A4, 34 bytes. slot $34; not heard
sfx_slot34:
	.word sfx_slot34_end - sfx_slot34_hdr
sfx_slot34_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot34_010 - sfx_slot34_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot34_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 16
	note G8, 6
	rest 6
	note G8, 36
	end
sfx_slot34_end:
