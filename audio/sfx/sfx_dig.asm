; sfx_dig (song $19)  ROM $08:EF7C, 30 bytes. slot $1C, port 3 via $00:8EE0 while digging ("Dig!")
sfx_dig:
	.word sfx_dig_end - sfx_dig_hdr
sfx_dig_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_dig_010 - sfx_dig_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_dig_010:
	tempo 255
	player_vol 255
	volume 127, 127
	instrument 10
	vol_env 2
	note G6, 26
	end
sfx_dig_end:
