; music_surface_set2 (song $0E)  ROM $08:8766, 1220 bytes. slot $16 of set 2 (not heard)
music_surface_set2:
	.word music_surface_set2_end - music_surface_set2_hdr
music_surface_set2_hdr:
	.word music_surface_set2_079 - music_surface_set2_hdr	; track 0 (voice 0)
	.word music_surface_set2_0B3 - music_surface_set2_hdr	; track 1 (voice 1)
	.word music_surface_set2_1C3 - music_surface_set2_hdr	; track 2 (voice 2)
	.word music_surface_set2_2B7 - music_surface_set2_hdr	; track 3 (voice 3)
	.word music_surface_set2_39C - music_surface_set2_hdr	; track 4 (voice 4)
	.word music_surface_set2_4A9 - music_surface_set2_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set2_010 - music_surface_set2_hdr	; track 7 (voice 7)
music_surface_set2_010:
	vol_env 2
	rest 100
music_surface_set2_014:
	loop_set 1, 5
music_surface_set2_017:
	volume 47, 47
	instrument 26
	portamento 29, E6, G6
	instrument 8
	volume 36, 36
	loop_set 0, 18
music_surface_set2_028:
	note C7, 11
	loop 0, music_surface_set2_028
	volume 47, 47
	instrument 26
	portamento 32, E6, G5
	rest 60
	loop 1, music_surface_set2_017
	rest 240
	instrument 27
	rest 80
	volume 0, 0
	loop_set 1, 2
music_surface_set2_049:
	vol_slide 60, 63, 63
	loop_set 0, 120
music_surface_set2_050:
	note C7, 2
	loop 0, music_surface_set2_050
	vol_slide 30, 31, 31
	loop_set 0, 120
music_surface_set2_05D:
	note C7, 2
	loop 0, music_surface_set2_05D
	vol_slide 10, 8, 8
	loop_set 0, 120
music_surface_set2_06A:
	note C7, 2
	loop 0, music_surface_set2_06A
	loop 1, music_surface_set2_049
	rest 30
	jump music_surface_set2_014
music_surface_set2_079:
	tempo 92
	player_vol 176
	volume 0, 117
	vol_env 3
	transpose 6
music_surface_set2_084:
	call music_surface_set2_08A
	jump music_surface_set2_084
music_surface_set2_08A:
	instrument 25
	note A6, 3
	note A6, 3
	instrument 24
	note C7, 3
	note B6, 3
	instrument 25
	note C7, 3
	note A6, 3
	note A6, 3
	instrument 24
	note C7, 3
	instrument 25
	note A6, 3
	instrument 24
	note B6, 3
	instrument 25
	note A6, 3
	instrument 24
	note B6, 3
	ret
music_surface_set2_0B3:
	instrument 23
	pitch_env 0
	fine_tune 120
music_surface_set2_0B9:
	volume 56, 56
	transpose 22
	vol_env 1
	loop_set 1, 2
music_surface_set2_0C3:
	loop_set 0, 2
music_surface_set2_0C6:
	rest 24
	call music_surface_set2_252
	rest 24
	call music_surface_set2_25F
	note A5, 3
	note G5, 3
	note A5, 3
	note As5, 3
	note B5, 3
	rest 9
	note B4, 3
	note D5, 3
	note E5, 3
	note D5, 3
	note B4, 3
	rest 9
	note C5, 3
	note E5, 3
	note G5, 3
	note B5, 3
	note C6, 3
	rest 3
	note D6, 3
	rest 3
	note C6, 3
	rest 21
	loop 0, music_surface_set2_0C6
	loop_set 0, 3
music_surface_set2_103:
	call music_surface_set2_16C
	note C6, 6
	note D6, 6
	note E6, 3
	note F6, 3
	rest 3
	note G6, 3
	rest 24
	loop 0, music_surface_set2_103
	call music_surface_set2_16C
	note G5, 3
	note A5, 3
	note B5, 3
	note C6, 3
	note D6, 3
	note E6, 3
	note F6, 3
	note G6, 3
	note A6, 3
	note B6, 3
	note C7, 3
	note D7, 3
	note E7, 3
	note F7, 3
	note G7, 3
	note A7, 3
	loop 1, music_surface_set2_0C3
	transpose 22
	vol_env 1
	call music_surface_set2_290
	note F7, 6
	note E7, 6
	note D7, 3
	note C7, 6
	note G6, 9
	note A6, 3
	note B6, 3
	note C7, 3
	note D7, 3
	note E7, 3
	note D7, 3
	call music_surface_set2_290
	note G7, 6
	note F7, 6
	note E7, 3
	note D7, 6
	note C7, 27
	jump music_surface_set2_0B9
music_surface_set2_16C:
	note A5, 6
	note B5, 6
	note C6, 3
	note D6, 3
	rest 3
	note E6, 3
	rest 24
	ret
music_surface_set2_17B:
	loop_set 0, 2
music_surface_set2_17E:
	note C6, 3
	note G5, 3
	note E6, 3
	note C6, 3
	note D6, 3
	note G5, 3
	note F6, 3
	note E6, 3
	loop 0, music_surface_set2_17E
	ret
music_surface_set2_193:
	loop_set 0, 2
music_surface_set2_196:
	note B5, 3
	note G5, 3
	note D6, 3
	note G5, 3
	note G6, 3
	note B5, 3
	note D6, 3
	note G6, 3
	loop 0, music_surface_set2_196
	ret
music_surface_set2_1AB:
	loop_set 0, 2
music_surface_set2_1AE:
	note F6, 3
	note C6, 3
	note F6, 3
	note G6, 3
	note F6, 3
	note A6, 3
	note G6, 3
	note F6, 3
	loop 0, music_surface_set2_1AE
	ret
music_surface_set2_1C3:
	instrument 19
	pitch_env 0
	fine_tune 210
	transpose 0
	loop_set 1, 2
music_surface_set2_1CE:
	loop_set 0, 2
music_surface_set2_1D1:
	vol_env 1
	volume 112, 80
	call music_surface_set2_252
	rest 24
	call music_surface_set2_25F
	rest 24
	volume 40, 72
	note A6, 3
	call music_surface_set2_26C
	note F5, 3
	note E5, 3
	note D5, 3
	note C5, 3
	note B4, 3
	note A4, 3
	note B5, 3
	volume 88, 56
	note C5, 3
	note E5, 3
	note G5, 3
	note B5, 3
	note C6, 3
	rest 3
	note D6, 3
	rest 3
	note C6, 3
	rest 21
	loop 0, music_surface_set2_1D1
	loop_set 0, 3
music_surface_set2_214:
	call music_surface_set2_27D
	rest 24
	call music_surface_set2_26C
	loop 0, music_surface_set2_214
	call music_surface_set2_27D
	note G5, 3
	note G5, 9
	note D6, 3
	note D6, 9
	note F6, 3
	note F6, 9
	note D6, 3
	note D6, 9
	loop 1, music_surface_set2_1CE
	call music_surface_set2_17B
	call music_surface_set2_193
	call music_surface_set2_1AB
	call music_surface_set2_193
	call music_surface_set2_17B
	call music_surface_set2_193
	call music_surface_set2_1AB
	call music_surface_set2_17B
	jump music_surface_set2_1C3
music_surface_set2_252:
	note G5, 3
	note A5, 3
	note G5, 3
	note A5, 3
	note G5, 3
	rest 9
	ret
music_surface_set2_25F:
	note F5, 3
	note A5, 3
	note F5, 3
	note A5, 3
	note F5, 3
	rest 9
	ret
music_surface_set2_26C:
	note G6, 3
	note F6, 3
	note E6, 3
	note D6, 3
	note C6, 3
	note B5, 3
	note A5, 3
	note G5, 3
	ret
music_surface_set2_27D:
	note A6, 9
	note E6, 3
	note E6, 6
	note A6, 6
	note A6, 3
	note B6, 3
	note C7, 3
	note D7, 3
	note E6, 12
	ret
music_surface_set2_290:
	note C7, 6
	note G6, 6
	note C7, 3
	note D7, 6
	note E7, 27
	note D7, 6
	note B6, 6
	note G6, 3
	note A6, 6
	note G6, 27
	rest 9
	note F6, 3
	note G6, 3
	note A6, 6
	note B6, 6
	note C7, 6
	note D7, 3
	note G7, 6
	note A7, 6
	ret
music_surface_set2_2B7:
	instrument 17
	pitch_env 0
	fine_tune 175
	transpose 11
	vol_env 2
music_surface_set2_2C1:
	volume 80, 80
	loop_set 1, 2
music_surface_set2_2C7:
	loop_set 0, 2
music_surface_set2_2CA:
	call music_surface_set2_369
	call music_surface_set2_369
	call music_surface_set2_376
	call music_surface_set2_376
	note C6, 6
	note C6, 6
	note E6, 3
	note F6, 3
	rest 3
	note G6, 3
	rest 3
	note Gs6, 3
	rest 3
	note A6, 3
	rest 3
	note As6, 3
	rest 3
	note As6, 3
	call music_surface_set2_369
	call music_surface_set2_369
	loop 0, music_surface_set2_2CA
	loop_set 0, 3
music_surface_set2_2FF:
	transpose 8
	call music_surface_set2_369
	call music_surface_set2_369
	transpose 11
	call music_surface_set2_369
	call music_surface_set2_369
	loop 0, music_surface_set2_2FF
	transpose 8
	call music_surface_set2_369
	call music_surface_set2_369
	transpose 11
	note G5, 3
	note G5, 3
	rest 3
	note G5, 3
	note B5, 3
	note C6, 3
	rest 3
	note Cs6, 3
	note D6, 3
	note E6, 3
	rest 3
	note F6, 3
	note A6, 6
	note B6, 6
	loop 1, music_surface_set2_2C7
	volume 96, 96
	call music_surface_set2_383
	transpose 6
	call music_surface_set2_383
	transpose 4
	call music_surface_set2_383
	transpose 6
	call music_surface_set2_383
	transpose 11
	call music_surface_set2_383
	transpose 6
	call music_surface_set2_383
	transpose 4
	call music_surface_set2_383
	transpose 11
	call music_surface_set2_383
	jump music_surface_set2_2C1
music_surface_set2_369:
	note C6, 3
	note C6, 3
	rest 3
	note C6, 3
	note G6, 6
	note C6, 6
	ret
music_surface_set2_376:
	note D6, 3
	note D6, 3
	rest 3
	note D6, 3
	note F6, 6
	note D6, 6
	ret
music_surface_set2_383:
	note C6, 6
	note C6, 6
	note C6, 3
	note C6, 3
	rest 3
	note C6, 3
	rest 3
	note C6, 3
	note C6, 3
	note C6, 3
	note C6, 6
	note C6, 6
	ret
music_surface_set2_39C:
	transpose 12
	pitch_env 0
	fine_tune 0
music_surface_set2_3A2:
	loop_set 1, 2
music_surface_set2_3A5:
	vol_env 1
	loop_set 0, 8
music_surface_set2_3AA:
	volume 56, 24
	instrument 21
	note C6, 12
	volume 24, 56
	instrument 5
	note E6, 9
	volume 56, 24
	instrument 21
	note C6, 3
	note C6, 12
	note C6, 3
	volume 24, 56
	instrument 5
	note E6, 3
	note E6, 3
	note E6, 3
	loop 0, music_surface_set2_3AA
	loop_set 0, 7
music_surface_set2_3D5:
	volume 56, 24
	instrument 21
	note C6, 6
	note C6, 6
	volume 24, 56
	instrument 5
	note E6, 9
	volume 56, 24
	instrument 21
	note C6, 3
	rest 3
	note C6, 6
	note C6, 3
	volume 24, 56
	instrument 5
	note E6, 9
	volume 56, 24
	instrument 21
	note C6, 3
	loop 0, music_surface_set2_3D5
	volume 56, 24
	instrument 21
	note C6, 6
	note C6, 6
	volume 24, 56
	instrument 5
	note E6, 9
	volume 56, 24
	instrument 21
	note C6, 3
	volume 24, 56
	instrument 5
	rest 3
	note E6, 3
	note E6, 3
	note E6, 3
	instrument 6
	vol_env 2
	volume 127, 64
	note A6, 6
	volume 64, 127
	note A6, 6
	vol_env 1
	loop 1, music_surface_set2_3A5
	loop_set 0, 7
music_surface_set2_43F:
	vol_env 1
	volume 56, 24
	instrument 21
	note C6, 12
	volume 24, 56
	instrument 5
	note E6, 9
	note E6, 3
	volume 56, 24
	instrument 21
	note C6, 3
	volume 24, 56
	instrument 5
	note E6, 3
	volume 56, 24
	instrument 21
	note C6, 6
	volume 24, 56
	instrument 5
	note E6, 6
	volume 56, 24
	instrument 21
	note C6, 6
	loop 0, music_surface_set2_43F
	instrument 6
	vol_env 2
	volume 127, 64
	note A7, 3
	volume 96, 96
	note A7, 3
	volume 64, 127
	note A6, 6
	vol_env 1
	instrument 5
	volume 96, 96
	note E6, 3
	rest 3
	note E6, 3
	note E6, 3
	note E6, 6
	note E6, 6
	note E6, 3
	note E6, 3
	note E6, 3
	note E6, 3
	jump music_surface_set2_3A2
music_surface_set2_4A9:
	transpose 12
	vol_env 2
	pitch_env 0
	fine_tune 0
	instrument 18
music_surface_set2_4B3:
	volume 37, 0
	note C7, 3
	volume 16, 0
	note C7, 3
	note C7, 3
	note C7, 3
	jump music_surface_set2_4B3
music_surface_set2_end:
