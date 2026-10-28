; sfx_queen_destroyed (song $33)  ROM $08:ECFA, 80 bytes. slot $4A, port 3: "The Red Queen has been destroyed. Black ants rule"
sfx_queen_destroyed:
	.word sfx_queen_destroyed_end - sfx_queen_destroyed_hdr
sfx_queen_destroyed_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word sfx_queen_destroyed_010 - sfx_queen_destroyed_hdr	; track 4 (voice 4)
	.word sfx_queen_destroyed_020 - sfx_queen_destroyed_hdr	; track 5 (voice 5)
	.word sfx_queen_destroyed_02E - sfx_queen_destroyed_hdr	; track 6 (voice 6)
	.word sfx_queen_destroyed_03E - sfx_queen_destroyed_hdr	; track 7 (voice 7)
sfx_queen_destroyed_010:
	tempo 127
	player_vol 255
	volume 79, 79
	instrument 19
	vol_env 2
	note C6, 12
	note E7, 22
	end
sfx_queen_destroyed_020:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 12
	note G7, 19
	end
sfx_queen_destroyed_02E:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 3
	note G6, 12
	note C8, 16
	end
sfx_queen_destroyed_03E:
	volume 79, 79
	instrument 19
	vol_env 4
	note C6, 3
	note E6, 3
	note G6, 3
	note C7, 12
	note C9, 13
	end
sfx_queen_destroyed_end:
