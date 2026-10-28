; sfx_fed_by_nestmate (song $40)  ROM $08:F4CD, 45 bytes. slot $58: "The Yellow Ant was fed by its nestmate"
sfx_fed_by_nestmate:
	.word sfx_fed_by_nestmate_end - sfx_fed_by_nestmate_hdr
sfx_fed_by_nestmate_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_fed_by_nestmate_010 - sfx_fed_by_nestmate_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_fed_by_nestmate_010:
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
	instrument 9
	volume 127, 127
	note G6, 24
	end
sfx_fed_by_nestmate_end:
