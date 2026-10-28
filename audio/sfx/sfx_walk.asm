; sfx_walk (song $18)  ROM $08:EF1C, 30 bytes. default filler for unused slots; port 3 via $00:8EE0 (only if port 3 idle) while the yellow ant walks
sfx_walk:
	.word sfx_walk_end - sfx_walk_hdr
sfx_walk_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_walk_010 - sfx_walk_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_walk_010:
	tempo 255
	player_vol 255
	volume 59, 59
	instrument 4
	vol_env 1
	note C9, 2
	end
sfx_walk_end:
