; music_yellow_ant_died (song $34)  ROM $08:ED4C, 82 bytes. slot $4C, port 0: "The Yellow Ant was defeated in battle by red ants"
music_yellow_ant_died:
	.word music_yellow_ant_died_end - music_yellow_ant_died_hdr
music_yellow_ant_died_hdr:
	.word music_yellow_ant_died_010 - music_yellow_ant_died_hdr	; track 0 (voice 0)
	.word music_yellow_ant_died_010 - music_yellow_ant_died_hdr	; track 1 (voice 1)
	.word music_yellow_ant_died_010 - music_yellow_ant_died_hdr	; track 2 (voice 2)
	.word music_yellow_ant_died_010 - music_yellow_ant_died_hdr	; track 3 (voice 3)
	.word music_yellow_ant_died_020 - music_yellow_ant_died_hdr	; track 4 (voice 4)
	.word music_yellow_ant_died_020 - music_yellow_ant_died_hdr	; track 5 (voice 5)
	.word music_yellow_ant_died_040 - music_yellow_ant_died_hdr	; track 6 (voice 6)
	.word music_yellow_ant_died_040 - music_yellow_ant_died_hdr	; track 7 (voice 7)
music_yellow_ant_died_010:
	tempo 127
	player_vol 143
	volume 79, 79
	instrument 7
	vol_env 2
	portamento 57, E6, E5
	end
music_yellow_ant_died_020:
	volume 79, 79
	vol_env 4
	instrument 5
	note A6, 3
	note A6, 6
	note A6, 3
	instrument 6
	note A7, 3
	note A7, 3
	note F7, 3
	note F7, 3
	note A6, 3
	note A6, 3
	instrument 22
	note A6, 27
	end
music_yellow_ant_died_040:
	volume 79, 79
	vol_env 2
	instrument 21
	note C7, 6
	note C7, 6
	note C7, 9
	note C7, 9
	note C7, 27
	end
music_yellow_ant_died_end:
