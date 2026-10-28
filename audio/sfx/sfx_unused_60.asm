; sfx_unused_60 (song $3C)  ROM $08:EF5C, 30 bytes. in the song pointer table but in no set list
sfx_unused_60:
	.word sfx_unused_60_end - sfx_unused_60_hdr
sfx_unused_60_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_unused_60_010 - sfx_unused_60_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_unused_60_010:
	tempo 255
	player_vol 255
	volume 79, 79
	instrument 11
	vol_env 1
	note F7, 2
	end
sfx_unused_60_end:
