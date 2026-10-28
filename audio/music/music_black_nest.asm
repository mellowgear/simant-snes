; music_black_nest (song $01)  ROM $08:9AB3, 750 bytes. slot $04: underground view of the black (player) colony
music_black_nest:
	.word music_black_nest_end - music_black_nest_hdr
music_black_nest_hdr:
	.word music_black_nest_010 - music_black_nest_hdr	; track 0 (voice 0)
	.word music_black_nest_0A7 - music_black_nest_hdr	; track 1 (voice 1)
	.word music_black_nest_183 - music_black_nest_hdr	; track 2 (voice 2)
	.word music_black_nest_20E - music_black_nest_hdr	; track 3 (voice 3)
	.word music_black_nest_246 - music_black_nest_hdr	; track 4 (voice 4)
	.word music_black_nest_2BE - music_black_nest_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_black_nest_010:
	tempo 127
	player_vol 176
	instrument 17
	transpose 11
	vol_env 4
	pitch_env 0
	volume 120, 40
	fine_tune 175
music_black_nest_021:
	loop_set 1, 2
music_black_nest_024:
	loop_set 0, 4
music_black_nest_027:
	note A5, 12
	note A5, 24
	rest 12
	note Cs6, 12
	note Cs6, 24
	rest 12
	note D6, 12
	note D6, 24
	rest 12
	note E5, 12
	note E5, 12
	note Gs5, 12
	note B5, 12
	loop 0, music_black_nest_027
	loop_set 0, 2
music_black_nest_048:
	note Fs5, 12
	note Fs5, 24
	rest 12
	note Gs5, 12
	note A5, 12
	note A5, 12
	rest 12
	note B5, 12
	note B5, 24
	rest 12
	note E5, 12
	note E5, 12
	note Gs5, 12
	note B5, 12
	loop 0, music_black_nest_048
	loop 1, music_black_nest_024
	loop_set 0, 2
music_black_nest_06F:
	call music_black_nest_09A
	rest 12
	note E6, 12
	note E6, 24
	rest 12
	note A5, 12
	note A5, 24
	rest 12
	call music_black_nest_09A
	rest 12
	note A5, 12
	note A5, 24
	rest 12
	note A5, 12
	note A5, 12
	note A5, 12
	note A5, 12
	loop 0, music_black_nest_06F
	jump music_black_nest_021
music_black_nest_09A:
	note D6, 12
	note D6, 24
	rest 12
	note B5, 12
	note B5, 12
	note B5, 12
	ret
music_black_nest_0A7:
	loop_set 1, 2
music_black_nest_0AA:
	instrument 7
	transpose 2
	vol_env 1
	pitch_env 0
	volume 40, 40
	fine_tune 215
	loop_set 0, 4
music_black_nest_0BA:
	note Cs7, 1
	note Cs8, 11
	note B6, 1
	note B7, 11
	note Cs7, 1
	note Cs8, 11
	note A6, 1
	note A7, 11
	note D7, 1
	note D8, 11
	note Cs7, 1
	note Cs8, 11
	note D7, 1
	note D8, 11
	note B6, 1
	note B7, 11
	note D7, 1
	note D8, 11
	note Cs7, 1
	note Cs8, 11
	note Fs7, 1
	note Fs8, 11
	note E7, 1
	note E8, 11
	rest 12
	note E7, 1
	note E8, 11
	note E7, 1
	note E8, 23
	loop 0, music_black_nest_0BA
	instrument 14
	transpose -2
	vol_env 4
	pitch_env 0
	volume 96, 96
	fine_tune 125
	loop_set 0, 2
music_black_nest_108:
	note A7, 12
	note Fs7, 12
	note A7, 6
	note B7, 6
	note Cs8, 6
	note B7, 6
	note Cs8, 24
	note Cs8, 6
	note B7, 6
	note A7, 6
	note Cs8, 6
	note B7, 12
	note Gs7, 12
	note E7, 12
	note Gs7, 12
	note B7, 12
	note D8, 12
	note Cs8, 12
	note B7, 12
	loop 0, music_black_nest_108
	loop 1, music_black_nest_0AA
	instrument 3
	transpose 13
	pitch_env 0
	volume 96, 96
	fine_tune 80
	vol_env 7
	loop_set 0, 2
music_black_nest_146:
	rest 24
	note Fs8, 12
	note E8, 12
	note D8, 12
	note Cs8, 12
	note D8, 12
	note Ds8, 12
	note E8, 12
	note Cs8, 12
	note B7, 12
	note A7, 12
	note E7, 12
	note Fs7, 24
	note Cs8, 12
	note D8, 12
	note E8, 12
	note Fs8, 12
	note A8, 12
	note Gs8, 12
	note Fs8, 12
	note E8, 12
	note D8, 12
	note Cs8, 12
	note B7, 12
	note A7, 12
	note Gs7, 12
	note A7, 48
	loop 0, music_black_nest_146
	jump music_black_nest_0A7
music_black_nest_183:
	instrument 14
	vol_env 7
	pitch_env 0
	volume 56, 120
	fine_tune 125
	transpose -2
music_black_nest_190:
	loop_set 1, 2
music_black_nest_193:
	loop_set 0, 4
music_black_nest_196:
	call music_black_nest_1ED
	loop 0, music_black_nest_196
	call music_black_nest_1BB
	call music_black_nest_1BB
	loop 1, music_black_nest_193
	loop_set 0, 4
music_black_nest_1AA:
	call music_black_nest_1DC
	transpose -7
	call music_black_nest_1DC
	transpose -2
	loop 0, music_black_nest_1AA
	jump music_black_nest_190
music_black_nest_1BB:
	rest 12
	note Fs8, 12
	rest 12
	note Fs8, 12
	rest 12
	note A8, 12
	rest 12
	note A8, 12
	rest 12
	note B8, 12
	rest 12
	note B8, 12
	rest 12
	note E8, 12
	rest 12
	note E8, 12
	ret
music_black_nest_1DC:
	rest 12
	note D9, 12
	rest 12
	note D9, 12
	rest 12
	note D9, 12
	rest 12
	note D9, 12
	ret
music_black_nest_1ED:
	rest 12
	note A8, 12
	rest 12
	note A8, 12
	rest 12
	note Cs9, 12
	rest 12
	note Cs9, 12
	rest 12
	note D9, 12
	rest 12
	note D9, 12
	rest 12
	note E9, 12
	rest 12
	note E9, 12
	ret
music_black_nest_20E:
	instrument 14
	vol_env 7
	pitch_env 0
	volume 56, 120
	fine_tune 125
music_black_nest_219:
	transpose -7
	loop_set 1, 2
music_black_nest_21E:
	loop_set 0, 4
music_black_nest_221:
	call music_black_nest_1ED
	loop 0, music_black_nest_221
	call music_black_nest_1BB
	call music_black_nest_1BB
	loop 1, music_black_nest_21E
	loop_set 0, 4
music_black_nest_235:
	call music_black_nest_1DC
	transpose -12
	call music_black_nest_1DC
	transpose -7
	loop 0, music_black_nest_235
	jump music_black_nest_219
music_black_nest_246:
	transpose 0
	vol_env 1
	pitch_env 0
	fine_tune 0
music_black_nest_24E:
	call music_black_nest_2A3
	instrument 15
	volume 120, 56
	note C6, 6
	instrument 18
	volume 24, 24
	note C8, 6
	call music_black_nest_2A3
	instrument 6
	volume 56, 120
	note A7, 6
	instrument 18
	volume 24, 24
	note C8, 6
	call music_black_nest_2A3
	instrument 6
	volume 88, 88
	note F7, 6
	instrument 18
	volume 24, 24
	note C8, 6
	loop_set 0, 2
music_black_nest_284:
	volume 26, 26
	note C8, 6
	volume 8, 8
	note C8, 6
	instrument 15
	volume 88, 88
	note A6, 6
	instrument 18
	volume 24, 24
	note C8, 6
	loop 0, music_black_nest_284
	jump music_black_nest_24E
music_black_nest_2A3:
	instrument 18
	volume 26, 26
	note C8, 6
	volume 8, 8
	note C8, 6
	note C8, 6
	note C8, 6
	volume 24, 24
	note C8, 6
	volume 8, 8
	note C8, 6
	ret
music_black_nest_2BE:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 0
	fine_tune 210
	volume 96, 96
music_black_nest_2CB:
	note A4, 12
	note A3, 12
	note A4, 12
	note A3, 12
	note A3, 12
	note A4, 12
	note A4, 12
	note A3, 12
	note A4, 12
	note A4, 12
	note A4, 12
	note A3, 12
	note A3, 12
	note A4, 12
	note A3, 12
	note A4, 12
	jump music_black_nest_2CB
music_black_nest_end:
