; sfx_lay_eggs (song $3F)  ROM $08:F46D, 94 bytes. slot $56: Worker/Soldier/Breeder egg menu
sfx_lay_eggs:
	.word sfx_lay_eggs_end - sfx_lay_eggs_hdr
sfx_lay_eggs_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word sfx_lay_eggs_010 - sfx_lay_eggs_hdr	; track 4 (voice 4)
	.word sfx_lay_eggs_020 - sfx_lay_eggs_hdr	; track 5 (voice 5)
	.word sfx_lay_eggs_02E - sfx_lay_eggs_hdr	; track 6 (voice 6)
	.word sfx_lay_eggs_045 - sfx_lay_eggs_hdr	; track 7 (voice 7)
sfx_lay_eggs_010:
	tempo 127
	player_vol 255
	volume 79, 79
	instrument 19
	vol_env 2
	note C6, 12
	note E7, 22
	end
sfx_lay_eggs_020:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 12
	note G7, 19
	end
sfx_lay_eggs_02E:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 3
	note G6, 12
	note C8, 16
	instrument 4
	volume 127, 127
	note C7, 12
	end
sfx_lay_eggs_045:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 3
	note G6, 3
	note C7, 12
	note C9, 13
	instrument 4
	volume 127, 127
	note C7, 12
	end
sfx_lay_eggs_end:
