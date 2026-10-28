; sfx_fight (song $20)  ROM $08:F042, 74 bytes. slot $26: yellow-vs-red fight cloud (heard)
sfx_fight:
	.word sfx_fight_end - sfx_fight_hdr
sfx_fight_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_fight_010 - sfx_fight_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_fight_010:
	tempo 240
	player_vol 255
	transpose -4
	volume 127, 127
	instrument 11
	note F7, 4
	note Gs7, 4
	note D7, 4
	note F7, 4
	note C7, 4
	note F7, 4
	note G7, 4
	note C7, 4
	note F7, 4
	note Gs7, 4
	note D7, 4
	note F7, 4
	note D7, 4
	note Gs7, 4
	note F7, 4
	note C7, 4
	note A7, 4
	note F7, 4
	note C7, 4
	note F7, 4
	note D7, 4
	note Gs7, 4
	note F7, 4
	end
sfx_fight_end:
