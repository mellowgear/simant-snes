; music_surface_set3 (song $0F)  ROM $08:9204, 1110 bytes. slot $16 of set 3 (not heard)
music_surface_set3:
	.word music_surface_set3_end - music_surface_set3_hdr
music_surface_set3_hdr:
	.word music_surface_set3_034 - music_surface_set3_hdr	; track 0 (voice 0)
	.word music_surface_set3_0D5 - music_surface_set3_hdr	; track 1 (voice 1)
	.word music_surface_set3_11B - music_surface_set3_hdr	; track 2 (voice 2)
	.word music_surface_set3_207 - music_surface_set3_hdr	; track 3 (voice 3)
	.word music_surface_set3_326 - music_surface_set3_hdr	; track 4 (voice 4)
	.word music_surface_set3_41F - music_surface_set3_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set3_010 - music_surface_set3_hdr	; track 7 (voice 7)
music_surface_set3_010:
	volume 127, 127
	instrument 25
music_surface_set3_015:
	note A5, 16
	note A5, 16
	note A5, 16
	note A5, 16
	rest 128
	note A5, 16
	note A5, 16
	rest 255
	note A5, 16
	note A5, 16
	note A5, 16
	note A5, 16
	note A5, 16
	rest 255
	jump music_surface_set3_015
music_surface_set3_034:
	tempo 80
	player_vol 176
	volume 48, 48
music_surface_set3_03B:
	instrument 23
	transpose -2
	vol_env 3
	pitch_env 1
	fine_tune 120
	loop_set 0, 2
music_surface_set3_048:
	call music_surface_set3_09B
	note Cs8, 3
	note D8, 3
	rest 3
	note Cs8, 3
	rest 6
	note B7, 24
	call music_surface_set3_09B
	note E7, 3
	note A7, 3
	note B7, 3
	note Cs8, 3
	note A7, 30
	loop 0, music_surface_set3_048
	instrument 24
	transpose -6
	vol_env 3
	pitch_env 0
	fine_tune 255
	call music_surface_set3_0C4
	note Cs8, 6
	note D8, 6
	note E8, 6
	note Fs8, 18
	note A8, 6
	note Gs8, 12
	note Fs8, 12
	note E8, 30
	call music_surface_set3_0C4
	note Fs7, 6
	note E7, 6
	note A7, 6
	note D8, 18
	note Cs8, 6
	note B7, 12
	note Gs7, 12
	note A7, 30
	jump music_surface_set3_03B
music_surface_set3_09B:
	note E7, 6
	note Gs7, 3
	note B7, 3
	rest 3
	note B7, 3
	note Cs8, 36
	note D8, 3
	note E8, 3
	rest 3
	note Cs8, 3
	rest 6
	note B7, 30
	note B7, 3
	note Cs8, 3
	rest 3
	note B7, 3
	rest 6
	note A7, 12
	note Fs7, 6
	note A7, 12
	ret
music_surface_set3_0C4:
	note Cs8, 6
	note D8, 6
	note E8, 6
	note Fs8, 30
	note Fs7, 6
	note E7, 6
	note A7, 6
	note E8, 30
	ret
music_surface_set3_0D5:
	instrument 20
	transpose 11
	pitch_env 0
	fine_tune 210
	rest 18
music_surface_set3_0DF:
	volume 72, 56
	vol_env 5
	loop_set 0, 2
music_surface_set3_0E7:
	note A5, 48
	note Gs5, 48
	note Fs5, 48
	note E5, 48
	note A5, 48
	note Gs5, 48
	note D5, 24
	note B5, 24
	note A5, 48
	loop 0, music_surface_set3_0E7
	volume 104, 88
	vol_env 6
	note Fs5, 48
	note E5, 48
	note Fs5, 24
	note Gs5, 12
	note Fs5, 12
	note E5, 48
	note Fs5, 48
	note A5, 48
	note D5, 24
	note B5, 24
	note A5, 48
	jump music_surface_set3_0DF
music_surface_set3_11B:
	rest 18
	rest 96
	rest 96
	rest 96
	rest 96
music_surface_set3_125:
	vol_env 1
	instrument 23
	transpose 10
	pitch_env 1
	fine_tune 120
	volume 32, 16
	call music_surface_set3_1AC
	instrument 20
	transpose -1
	pitch_env 0
	fine_tune 210
	volume 127, 112
	vol_env 4
	note Fs7, 24
	note Gs7, 12
	note A7, 12
	note E7, 24
	note Gs7, 12
	note A7, 12
	note D7, 24
	note Gs7, 12
	note A7, 12
	vol_env 3
	note E7, 12
	note Gs7, 12
	note A7, 12
	note B7, 12
	vol_env 4
	note Fs7, 24
	note Gs7, 12
	note A7, 12
	note E7, 24
	note Gs7, 12
	note A7, 12
	note D7, 24
	note A7, 12
	note B7, 12
	vol_env 4
	note A7, 48
	instrument 19
	vol_env 1
	pitch_env 0
	transpose -12
	fine_tune 210
	volume 32, 48
	call music_surface_set3_1AC
	jump music_surface_set3_125
music_surface_set3_189:
	loop_set 0, 4
music_surface_set3_18C:
	call music_surface_set3_1A3
	loop 0, music_surface_set3_18C
	loop_set 0, 4
music_surface_set3_196:
	note Gs7, 3
	note E7, 3
	note B7, 3
	note E7, 3
	loop 0, music_surface_set3_196
	ret
music_surface_set3_1A3:
	note A7, 3
	note E7, 3
	note Cs8, 3
	note A7, 3
	ret
music_surface_set3_1AC:
	call music_surface_set3_189
	loop_set 0, 4
music_surface_set3_1B2:
	note Fs7, 3
	note D7, 3
	note A7, 3
	note D7, 3
	loop 0, music_surface_set3_1B2
	loop_set 0, 4
music_surface_set3_1C1:
	note Gs7, 3
	note E7, 3
	note B7, 3
	note E7, 3
	loop 0, music_surface_set3_1C1
	call music_surface_set3_189
	note D7, 3
	note E7, 3
	note Fs7, 3
	note Gs7, 3
	note A7, 3
	note B7, 3
	note Cs8, 3
	note D8, 3
	note E7, 3
	note Fs7, 3
	note Gs7, 3
	note A7, 3
	note B7, 3
	note Cs8, 3
	note D8, 3
	note B7, 3
	call music_surface_set3_1A3
	call music_surface_set3_1A3
	note A7, 3
	note B7, 3
	note Cs8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note Gs8, 3
	note Cs9, 3
	ret
music_surface_set3_207:
	instrument 17
	pitch_env 0
	volume 40, 56
	fine_tune 175
	vol_env 2
	rest 18
music_surface_set3_214:
	loop_set 0, 2
music_surface_set3_217:
	transpose 11
	call music_surface_set3_2EC
	note Gs5, 6
	note Gs6, 6
	note G6, 3
	note Gs6, 3
	rest 3
	note E6, 3
	rest 3
	note Gs6, 3
	rest 3
	note Gs6, 3
	note G6, 3
	note Gs6, 3
	rest 3
	note E5, 3
	transpose 8
	call music_surface_set3_2EC
	transpose 11
	note E5, 6
	note E6, 6
	note Gs6, 3
	note A6, 3
	rest 3
	note B6, 3
	rest 3
	note Cs7, 3
	rest 3
	note B6, 3
	note Gs6, 6
	note E6, 6
	transpose 11
	call music_surface_set3_2EC
	note Gs5, 6
	note Gs6, 6
	note G6, 3
	note Gs6, 3
	rest 3
	note E6, 3
	rest 3
	note Gs6, 3
	rest 3
	note Gs6, 3
	note G6, 3
	note Gs6, 3
	rest 3
	note E5, 3
	transpose 11
	note D6, 6
	note D6, 6
	note Fs6, 3
	note Gs6, 3
	rest 3
	note A6, 3
	note E6, 6
	note E6, 6
	note B6, 3
	note A6, 3
	rest 3
	note Gs6, 3
	call music_surface_set3_2EC
	loop 0, music_surface_set3_217
	transpose 11
	call music_surface_set3_309
	transpose 13
	call music_surface_set3_309
	transpose 11
	call music_surface_set3_309
	transpose 13
	call music_surface_set3_309
	transpose 11
	call music_surface_set3_309
	transpose 6
	call music_surface_set3_309
	transpose 11
	note D6, 3
	note D6, 6
	note Fs6, 3
	note Fs6, 6
	note A6, 3
	note A6, 6
	note Cs7, 3
	note Cs7, 6
	note E6, 3
	note Fs6, 3
	note Gs6, 3
	note B6, 3
	note A5, 6
	note A5, 6
	note Cs6, 3
	note D6, 3
	rest 3
	note E6, 3
	note Fs6, 3
	note Gs6, 3
	rest 3
	note A6, 3
	note B6, 6
	note Gs6, 6
	jump music_surface_set3_214
music_surface_set3_2EC:
	note A5, 6
	note A6, 6
	note Gs6, 3
	note A6, 3
	rest 3
	note E5, 3
	rest 3
	note A5, 3
	rest 3
	note A6, 3
	note Gs6, 3
	note A6, 3
	rest 3
	note E5, 3
	ret
music_surface_set3_309:
	note D6, 3
	note D7, 3
	note D6, 3
	note Fs6, 3
	note Fs7, 3
	note Fs6, 3
	note A6, 3
	note A7, 3
	note A6, 3
	note D6, 3
	note D7, 3
	note D6, 3
	note Fs6, 6
	note D6, 6
	ret
music_surface_set3_326:
	transpose 12
	vol_env 1
	pitch_env 0
	fine_tune 0
	rest 18
	rest 96
	rest 96
	rest 96
	rest 84
	instrument 6
	volume 112, 0
	note B7, 3
	volume 80, 32
	note G7, 3
	volume 32, 80
	note A6, 3
	volume 0, 112
	note C6, 3
music_surface_set3_34E:
	volume 56, 56
	call music_surface_set3_3C4
	call music_surface_set3_3A7
	instrument 6
	volume 112, 0
	note A6, 3
	note A6, 3
	volume 0, 112
	note C6, 3
	note C6, 3
	volume 56, 56
	call music_surface_set3_3A7
	note C6, 3
	note C6, 3
	note C6, 3
	note C6, 3
	call music_surface_set3_3C4
	jump music_surface_set3_34E
music_surface_set3_37B:
	instrument 21
	note C6, 12
	instrument 5
	note E6, 12
	instrument 21
	note C6, 6
	note C6, 6
	ret
music_surface_set3_38A:
	instrument 21
	note C6, 9
	note C6, 3
	instrument 5
	note E6, 9
	instrument 21
	note C6, 3
	note C6, 6
	note C6, 3
	note C6, 3
	instrument 5
	note E6, 9
	instrument 21
	note C6, 3
	ret
music_surface_set3_3A7:
	loop_set 0, 3
music_surface_set3_3AA:
	call music_surface_set3_38A
	loop 0, music_surface_set3_3AA
	instrument 21
	note C6, 9
	note C6, 3
	instrument 5
	note E6, 12
	note E6, 3
	note E6, 3
	rest 3
	note E6, 3
	ret
music_surface_set3_3C4:
	loop_set 0, 3
music_surface_set3_3C7:
	call music_surface_set3_37B
	instrument 5
	note E6, 12
	loop 0, music_surface_set3_3C7
	call music_surface_set3_37B
	instrument 5
	note E6, 3
	note E6, 3
	rest 3
	note E6, 3
	loop_set 0, 3
music_surface_set3_3E2:
	call music_surface_set3_37B
	instrument 5
	note E6, 12
	loop 0, music_surface_set3_3E2
	instrument 5
	note E6, 3
	note E6, 3
	rest 3
	note E6, 3
	note E6, 6
	note E6, 3
	note E6, 3
	instrument 6
	volume 112, 0
	note B7, 3
	note B7, 3
	volume 80, 32
	note G7, 3
	note G7, 3
	volume 32, 80
	note A6, 3
	note A6, 3
	volume 0, 112
	note C6, 3
	note C6, 3
	volume 56, 56
	ret
music_surface_set3_41F:
	instrument 18
	vol_env 2
	transpose 12
	rest 18
music_surface_set3_427:
	loop_set 0, 64
music_surface_set3_42A:
	call music_surface_set3_447
	loop 0, music_surface_set3_42A
	loop_set 0, 32
music_surface_set3_434:
	volume 26, 26
	note G7, 6
	volume 8, 8
	note G7, 3
	note G7, 3
	loop 0, music_surface_set3_434
	jump music_surface_set3_427
music_surface_set3_447:
	volume 26, 26
	note C7, 3
	volume 8, 8
	note C7, 3
	note C7, 3
	note C7, 3
	ret
music_surface_set3_end:
