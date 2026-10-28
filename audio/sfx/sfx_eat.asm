; sfx_eat (song $28)  ROM $08:F3FB, 38 bytes. slot $30: "The Yellow Ant regained its strength"
sfx_eat:
	.word sfx_eat_end - sfx_eat_hdr
sfx_eat_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_eat_010 - sfx_eat_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_eat_010:
	tempo 230
	player_vol 255
	volume 127, 127
	instrument 19
	fine_tune 210
	vol_env 2
	note C7, 5
	note G7, 5
	note E7, 5
	note C8, 24
	end
sfx_eat_end:
