; sfx_hungry (song $1C)  ROM $08:EF9C, 64 bytes. slot $20, port 3: "The Yellow Ant is HUNGRY"
sfx_hungry:
	.word sfx_hungry_end - sfx_hungry_hdr
sfx_hungry_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_hungry_010 - sfx_hungry_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_hungry_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 14
	transpose -31
	call sfx_hungry_037
	transpose -26
	call sfx_hungry_037
	transpose -24
	call sfx_hungry_037
	transpose -19
	portamento 7, C9, C8
	portamento 21, C8, G10
	rest 1
	end
sfx_hungry_037:
	portamento 7, C9, C8
	portamento 7, C8, G9
	ret
sfx_hungry_end:
