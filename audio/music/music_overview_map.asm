; music_overview_map (song $00)  ROM $08:A11B, 690 bytes. slot $02 in game sets: Surface/Nest Overview and trail-scent map screens
music_overview_map:
	.word music_overview_map_end - music_overview_map_hdr
music_overview_map_hdr:
	.word music_overview_map_010 - music_overview_map_hdr	; track 0 (voice 0)
	.word music_overview_map_0C5 - music_overview_map_hdr	; track 1 (voice 1)
	.word music_overview_map_19A - music_overview_map_hdr	; track 2 (voice 2)
	.word music_overview_map_204 - music_overview_map_hdr	; track 3 (voice 3)
	.word music_overview_map_29C - music_overview_map_hdr	; track 4 (voice 4)
	.word music_overview_map_2A7 - music_overview_map_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_overview_map_010:
	tempo 80
	player_vol 176
	instrument 14
	transpose 10
	pitch_env 0
	volume 79, 95
	fine_tune 125
	vol_env 1
music_overview_map_021:
	loop_set 0, 2
music_overview_map_024:
	call music_overview_map_072
	call music_overview_map_0B7
	call music_overview_map_099
	call music_overview_map_0B0
	call music_overview_map_0BE
	call music_overview_map_072
	call music_overview_map_0B0
	call music_overview_map_08F
	call music_overview_map_08F
	loop 0, music_overview_map_024
	loop_set 0, 2
music_overview_map_046:
	call music_overview_map_0A3
	call music_overview_map_068
	call music_overview_map_088
	call music_overview_map_0A3
	call music_overview_map_068
	call music_overview_map_08F
	note E6, 6
	note E6, 3
	note E6, 3
	call music_overview_map_0B7
	loop 0, music_overview_map_046
	jump music_overview_map_021
music_overview_map_068:
	note A5, 6
	note A5, 3
	note A5, 3
	call music_overview_map_0B0
	ret
music_overview_map_072:
	call music_overview_map_088
	call music_overview_map_099
	call music_overview_map_0B0
	call music_overview_map_0BE
	call music_overview_map_0A3
	note A5, 6
	note A5, 3
	note A5, 3
	ret
music_overview_map_088:
	call music_overview_map_08F
	call music_overview_map_08F
	ret
music_overview_map_08F:
	call music_overview_map_0B7
	note G5, 6
	note G5, 3
	note G5, 3
	ret
music_overview_map_099:
	note G5, 6
	note G5, 3
	note G5, 3
	call music_overview_map_0BE
	ret
music_overview_map_0A3:
	note F5, 6
	note F5, 3
	note F5, 3
	note F5, 6
	note F5, 3
	note F5, 3
	ret
music_overview_map_0B0:
	note B5, 6
	note B5, 3
	note B5, 3
	ret
music_overview_map_0B7:
	note C6, 6
	note C6, 3
	note C6, 3
	ret
music_overview_map_0BE:
	note D6, 6
	note D6, 3
	note D6, 3
	ret
music_overview_map_0C5:
	instrument 7
	transpose 14
	vol_env 1
	pitch_env 0
	volume 56, 56
	fine_tune 215
	loop_set 0, 2
music_overview_map_0D5:
	call music_overview_map_13C
	note F6, 3
	note G6, 3
	note A6, 3
	note B6, 3
	note C7, 36
	note G6, 3
	note B6, 3
	note C7, 3
	note Cs7, 3
	note D7, 3
	note E7, 3
	note F7, 3
	note G7, 3
	note F7, 3
	note E7, 3
	note D7, 3
	note C7, 3
	note B6, 3
	note D7, 3
	note C7, 3
	note B6, 3
	call music_overview_map_13C
	note F6, 3
	note A6, 3
	note B6, 3
	note C7, 3
	note D7, 6
	note E7, 6
	note F7, 12
	note A7, 12
	note G7, 3
	note F7, 3
	note E7, 3
	note D7, 3
	note C7, 3
	note B6, 3
	note A6, 3
	note B6, 3
	note C7, 24
	loop 0, music_overview_map_0D5
	instrument 14
	transpose 22
	pitch_env 0
	volume 96, 96
	fine_tune 125
	call music_overview_map_17E
	jump music_overview_map_0C5
music_overview_map_13C:
	rest 12
	note E7, 3
	note F7, 3
	note E7, 3
	note D7, 3
	note C7, 24
	rest 6
	note G6, 3
	note A6, 3
	note B6, 6
	note C7, 6
	note G7, 6
	note B6, 6
	note D7, 6
	note G6, 6
	ret
music_overview_map_15B:
	rest 6
	note F7, 3
	note E7, 3
	note F7, 3
	note E7, 3
	note D7, 3
	note C7, 3
	note C7, 3
	note D7, 3
	note E7, 18
	rest 3
	note G6, 3
	note A6, 3
	note B6, 3
	note C7, 3
	note D7, 3
	note E7, 3
	ret
music_overview_map_17E:
	vol_env 1
	loop_set 0, 2
music_overview_map_183:
	call music_overview_map_15B
	note C7, 3
	note E7, 3
	note F7, 3
	note G7, 18
	call music_overview_map_15B
	note D7, 3
	note C7, 24
	loop 0, music_overview_map_183
	ret
music_overview_map_19A:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 0
	fine_tune 210
	loop_set 1, 4
music_overview_map_1A7:
	volume 112, 0
	loop_set 0, 2
music_overview_map_1AD:
	note C8, 6
	note E8, 6
	note G8, 6
	note E8, 6
	loop 0, music_overview_map_1AD
	volume 0, 112
	loop_set 0, 2
music_overview_map_1BF:
	note B7, 6
	note G7, 6
	note D8, 6
	note G7, 6
	loop 0, music_overview_map_1BF
	volume 112, 0
	loop_set 0, 2
music_overview_map_1D1:
	note D8, 6
	note A7, 6
	note F8, 6
	note A7, 6
	loop 0, music_overview_map_1D1
	volume 0, 112
	loop_set 0, 2
music_overview_map_1E3:
	note C8, 6
	note G7, 6
	note E8, 6
	note G7, 6
	loop 0, music_overview_map_1E3
	loop 1, music_overview_map_1A7
	instrument 14
	transpose 17
	pitch_env 0
	volume 96, 96
	fine_tune 125
	call music_overview_map_17E
	jump music_overview_map_19A
music_overview_map_204:
	call music_overview_map_20F
	transpose -2
music_overview_map_209:
	call music_overview_map_21B
	jump music_overview_map_209
music_overview_map_20F:
	instrument 14
	vol_env 7
	pitch_env 0
	volume 112, 80
	fine_tune 125
	ret
music_overview_map_21B:
	loop_set 1, 2
music_overview_map_21E:
	call music_overview_map_25B
	call music_overview_map_267
	call music_overview_map_273
	call music_overview_map_267
	call music_overview_map_25B
	call music_overview_map_267
	rest 6
	note G8, 6
	rest 6
	note G8, 6
	rest 6
	note F8, 6
	rest 6
	note F8, 6
	call music_overview_map_25B
	loop 1, music_overview_map_21E
	loop_set 1, 2
music_overview_map_24A:
	call music_overview_map_28B
	call music_overview_map_27F
	call music_overview_map_28B
	call music_overview_map_25B
	loop 1, music_overview_map_24A
	ret
music_overview_map_25B:
	loop_set 0, 4
music_overview_map_25E:
	rest 6
	note C9, 6
	loop 0, music_overview_map_25E
	ret
music_overview_map_267:
	loop_set 0, 4
music_overview_map_26A:
	rest 6
	note G8, 6
	loop 0, music_overview_map_26A
	ret
music_overview_map_273:
	loop_set 0, 4
music_overview_map_276:
	rest 6
	note F8, 6
	loop 0, music_overview_map_276
	ret
music_overview_map_27F:
	loop_set 0, 4
music_overview_map_282:
	rest 6
	note C8, 6
	loop 0, music_overview_map_282
	ret
music_overview_map_28B:
	rest 6
	note F8, 6
	rest 6
	note A8, 6
	rest 6
	note C9, 6
	rest 6
	note F9, 6
	ret
music_overview_map_29C:
	call music_overview_map_20F
	transpose -7
music_overview_map_2A1:
	call music_overview_map_21B
	jump music_overview_map_2A1
music_overview_map_2A7:
	call music_overview_map_20F
	transpose -10
	call music_overview_map_21B
	jump music_overview_map_2A1
music_overview_map_end:
