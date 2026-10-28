; sfx_slot32 (song $29)  ROM $08:F284, 30 bytes. slot $32; not heard
sfx_slot32:
	.word sfx_slot32_end - sfx_slot32_hdr
sfx_slot32_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot32_010 - sfx_slot32_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot32_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 16
	note G8, 36
	end
sfx_slot32_end:
