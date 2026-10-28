; music_graphs (song $08)  ROM $08:BD96, 361 bytes. slot $12: History Graph and Status screens
music_graphs:
	.word music_graphs_end - music_graphs_hdr
music_graphs_hdr:
	.word music_graphs_010 - music_graphs_hdr	; track 0 (voice 0)
	.word music_graphs_052 - music_graphs_hdr	; track 1 (voice 1)
	.word music_graphs_0B6 - music_graphs_hdr	; track 2 (voice 2)
	.word music_graphs_0C9 - music_graphs_hdr	; track 3 (voice 3)
	.word music_graphs_10F - music_graphs_hdr	; track 4 (voice 4)
	.word music_graphs_124 - music_graphs_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_graphs_010:
	tempo 96
	player_vol 144
	instrument 17
	transpose -1
	vol_env 4
	pitch_env 0
	volume 96, 96
	fine_tune 175
	rest 18
music_graphs_023:
	loop_set 0, 3
music_graphs_026:
	note C7, 6
	note C8, 6
	loop 0, music_graphs_026
	loop_set 0, 3
music_graphs_031:
	note F6, 6
	note F7, 6
	loop 0, music_graphs_031
	loop_set 0, 3
music_graphs_03C:
	note G6, 6
	note G7, 6
	loop 0, music_graphs_03C
	loop_set 0, 3
music_graphs_047:
	note C7, 6
	note C8, 6
	loop 0, music_graphs_047
	jump music_graphs_023
music_graphs_052:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 10
	rest 18
music_graphs_05C:
	volume 120, 72
	call music_graphs_065
	jump music_graphs_05C
music_graphs_065:
	vol_env 2
	portamento 3, G7, C8
	note C8, 2
	rest 1
	vol_env 1
	note C8, 6
	note C8, 12
	note E8, 3
	note E8, 6
	note E8, 3
	vol_env 2
	portamento 3, F7, A7
	note A7, 2
	rest 1
	vol_env 1
	note A7, 6
	note A7, 12
	note F7, 3
	note F7, 6
	note A7, 3
	vol_env 2
	portamento 3, G7, B7
	note B7, 2
	rest 1
	vol_env 1
	note B7, 6
	note B7, 12
	note B7, 3
	note B7, 6
	note B7, 3
	vol_env 1
	note C9, 6
	note G8, 6
	note E8, 3
	note D8, 6
	note C8, 9
	note C9, 6
	ret
music_graphs_0B6:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 5
	rest 18
music_graphs_0C0:
	volume 72, 120
	call music_graphs_065
	jump music_graphs_0C0
music_graphs_0C9:
	volume 56, 56
	instrument 11
	pitch_env 0
	fine_tune 125
	vol_env 1
	transpose -12
	rest 18
music_graphs_0D8:
	call music_graphs_0DE
	jump music_graphs_0D8
music_graphs_0DE:
	note E8, 6
	note C8, 6
	note G7, 6
	note E8, 6
	note C8, 6
	note G7, 6
	note F8, 6
	note D8, 6
	note A7, 6
	note F8, 6
	note D8, 6
	note A7, 6
	note D8, 6
	note B7, 6
	note G7, 6
	note D8, 6
	note F8, 6
	note D8, 6
	note C8, 6
	note G7, 6
	note G8, 6
	note F8, 6
	note E8, 6
	note D8, 6
	ret
music_graphs_10F:
	volume 112, 112
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 1
	transpose 10
	rest 18
music_graphs_11E:
	call music_graphs_0DE
	jump music_graphs_11E
music_graphs_124:
	volume 96, 96
	pitch_env 0
	fine_tune 125
	vol_env 2
	instrument 5
	note C7, 3
	note C7, 3
	note C7, 6
	note C7, 3
	note C7, 3
music_graphs_139:
	loop_set 0, 5
music_graphs_13C:
	rest 6
	instrument 5
	volume 120, 72
	note C7, 6
	rest 6
	volume 72, 120
	note C7, 6
	loop 0, music_graphs_13C
	volume 120, 72
	instrument 15
	note C7, 6
	instrument 5
	note C7, 3
	note C7, 3
	volume 72, 120
	note C7, 6
	note C7, 3
	note C7, 3
	jump music_graphs_139
music_graphs_end:
