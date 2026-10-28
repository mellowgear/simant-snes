; music_surface_full_game (song $15)  ROM $08:965C, 1109 bytes. slot $16 of set 9: surface in the full game
music_surface_full_game:
	.word music_surface_full_game_end - music_surface_full_game_hdr
music_surface_full_game_hdr:
	.word music_surface_full_game_010 - music_surface_full_game_hdr	; track 0 (voice 0)
	.word music_surface_full_game_099 - music_surface_full_game_hdr	; track 1 (voice 1)
	.word music_surface_full_game_1B6 - music_surface_full_game_hdr	; track 2 (voice 2)
	.word music_surface_full_game_25D - music_surface_full_game_hdr	; track 3 (voice 3)
	.word music_surface_full_game_306 - music_surface_full_game_hdr	; track 4 (voice 4)
	.word music_surface_full_game_34C - music_surface_full_game_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_surface_full_game_010:
	tempo 210
	player_vol 176
	instrument 14
	transpose 10
	vol_env 8
	pitch_env 0
	volume 120, 104
	fine_tune 125
music_surface_full_game_021:
	loop_set 1, 2
music_surface_full_game_024:
	loop_set 0, 2
music_surface_full_game_027:
	call music_surface_full_game_042
	note E6, 24
	call music_surface_full_game_042
	note A5, 24
	loop 0, music_surface_full_game_027
	call music_surface_full_game_072
	loop 1, music_surface_full_game_024
	call music_surface_full_game_072
	jump music_surface_full_game_021
music_surface_full_game_042:
	note Cs6, 24
	note B5, 24
	note A5, 24
	note Gs5, 24
	note D6, 24
	note Cs6, 24
	note B5, 24
	note E5, 24
	note Fs5, 24
	note Gs5, 24
	note A5, 24
	note B5, 24
	note A5, 24
	note B5, 24
	note Cs6, 24
	ret
music_surface_full_game_061:
	note D6, 24
	note Fs6, 24
	note Gs6, 24
	note A6, 24
	note A5, 24
	note Cs6, 24
	note E6, 24
	note A5, 24
	ret
music_surface_full_game_072:
	call music_surface_full_game_061
	note B5, 24
	note Cs6, 24
	note D6, 24
	note Ds6, 24
	note E6, 24
	note Gs6, 24
	note B6, 24
	note E6, 24
	call music_surface_full_game_061
	note E5, 24
	note Gs5, 24
	note A5, 24
	note B5, 24
	note A5, 24
	note Cs6, 24
	note E6, 24
	note A5, 24
	ret
music_surface_full_game_099:
	instrument 24
	transpose 6
	vol_env 1
	pitch_env 0
	volume 88, 88
	fine_tune 255
	loop_set 1, 2
music_surface_full_game_0A9:
	loop_set 0, 2
music_surface_full_game_0AC:
	transpose 6
	call music_surface_full_game_157
	note D6, 18
	note E6, 6
	note Fs6, 18
	note A6, 24
	note Gs6, 6
	note A6, 18
	note B6, 6
	note E6, 18
	note Gs6, 6
	note A6, 18
	note B6, 54
	call music_surface_full_game_157
	note D6, 18
	note E6, 6
	note Fs6, 18
	note A6, 6
	note Gs6, 18
	note A6, 6
	note B6, 18
	note Cs7, 6
	note A5, 18
	note Cs6, 6
	note E6, 18
	note Gs6, 6
	note A6, 48
	loop 0, music_surface_full_game_0AC
	transpose -6
	volume 96, 96
	call music_surface_full_game_16E
	note D6, 18
	note Fs6, 6
	note Gs6, 18
	note A6, 6
	note B6, 18
	note Cs7, 6
	note D6, 18
	note Ds6, 6
	note E7, 18
	note E7, 6
	note Fs7, 18
	note E7, 30
	note Cs7, 8
	note D7, 8
	note E7, 8
	call music_surface_full_game_16E
	note D7, 18
	note Cs7, 6
	note B6, 18
	note A6, 6
	note Gs6, 18
	note Fs6, 6
	note E6, 18
	note Gs6, 6
	note A6, 8
	note B6, 8
	note Cs7, 8
	note E7, 18
	note Gs6, 6
	note A6, 48
	loop 1, music_surface_full_game_0A9
	instrument 7
	transpose 2
	pitch_env 0
	volume 96, 96
	fine_tune 215
	call music_surface_full_game_18B
	note E7, 24
	note Fs7, 24
	vol_env 4
	note E7, 48
	call music_surface_full_game_18B
	note E7, 18
	note Fs7, 6
	note Gs7, 24
	vol_env 4
	note A7, 48
	jump music_surface_full_game_099
music_surface_full_game_157:
	note Cs7, 18
	note A6, 6
	note E6, 18
	note Cs7, 54
	note D7, 18
	note Cs7, 6
	note B6, 18
	note A6, 6
	note Gs6, 18
	note E6, 24
	note E6, 6
	ret
music_surface_full_game_16E:
	note D7, 24
	rest 18
	note Fs7, 24
	note E7, 6
	note D7, 8
	note Cs7, 8
	note B6, 8
	note A6, 8
	note Gs6, 8
	note Fs6, 8
	note E6, 8
	note Fs6, 8
	note Gs6, 8
	note A6, 48
	ret
music_surface_full_game_18B:
	vol_env 4
	note D7, 24
	rest 18
	vol_env 1
	note E7, 6
	note Fs7, 18
	note G7, 6
	note Gs7, 18
	note A7, 6
	note Cs7, 18
	note D7, 6
	note Ds7, 18
	note E7, 54
	note Fs6, 18
	note Gs6, 6
	note A6, 18
	note As6, 6
	note B6, 18
	note Cs7, 6
	note D7, 18
	note Ds7, 6
	ret
music_surface_full_game_1B6:
	instrument 14
	transpose 22
	pitch_env 0
	volume 80, 96
	fine_tune 125
music_surface_full_game_1C1:
	loop_set 1, 2
music_surface_full_game_1C4:
	vol_env 1
	loop_set 0, 2
music_surface_full_game_1C9:
	call music_surface_full_game_23A
	rest 24
	note E6, 8
	rest 8
	note E6, 8
	note B5, 18
	note E6, 6
	note Gs6, 24
	call music_surface_full_game_23A
	rest 18
	note E6, 6
	note A6, 24
	note B6, 24
	note E7, 24
	loop 0, music_surface_full_game_1C9
	vol_env 7
	call music_surface_full_game_1FA
	loop 1, music_surface_full_game_1C4
	call music_surface_full_game_1FA
	jump music_surface_full_game_1C1
music_surface_full_game_1FA:
	call music_surface_full_game_229
	note Gs6, 18
	note Gs6, 6
	rest 18
	note Gs6, 6
	rest 18
	note Gs6, 6
	note As6, 18
	note A6, 6
	note E7, 24
	note E7, 24
	note E7, 24
	note E7, 24
	call music_surface_full_game_229
	note E7, 24
	note E7, 24
	note E7, 24
	note E7, 24
	note E6, 24
	note E6, 24
	note E6, 24
	note E6, 24
	ret
music_surface_full_game_229:
	note D6, 24
	note D6, 24
	note E6, 24
	note A6, 24
	note Cs6, 24
	note D6, 24
	note E6, 24
	note D6, 24
	ret
music_surface_full_game_23A:
	rest 24
	rest 18
	note E6, 30
	note E6, 24
	rest 24
	note D6, 24
	rest 24
	note Cs6, 8
	rest 8
	note B5, 8
	note Fs6, 24
	rest 18
	note Fs6, 6
	rest 18
	note Fs6, 6
	rest 18
	note Fs6, 6
	ret
music_surface_full_game_25D:
	instrument 14
	transpose 22
	pitch_env 0
	volume 80, 96
	fine_tune 125
	rest 1
music_surface_full_game_26A:
	loop_set 1, 2
music_surface_full_game_26D:
	vol_env 1
	loop_set 0, 2
music_surface_full_game_272:
	call music_surface_full_game_2E3
	rest 24
	note B5, 8
	rest 8
	note B5, 8
	note E6, 18
	note Gs6, 6
	note B6, 24
	call music_surface_full_game_2E3
	rest 18
	note A6, 6
	note Cs7, 24
	note E7, 24
	note A7, 24
	loop 0, music_surface_full_game_272
	vol_env 7
	call music_surface_full_game_2A3
	loop 1, music_surface_full_game_26D
	call music_surface_full_game_2A3
	jump music_surface_full_game_26A
music_surface_full_game_2A3:
	call music_surface_full_game_2D2
	note B6, 18
	note B6, 6
	rest 18
	note B6, 6
	rest 18
	note B6, 6
	note Cs7, 18
	note D7, 6
	note B6, 24
	note B6, 24
	note B6, 24
	note B6, 24
	call music_surface_full_game_2D2
	note B6, 24
	note B6, 24
	note B6, 24
	note B6, 24
	note A6, 24
	note A6, 24
	note A6, 24
	note A6, 24
	ret
music_surface_full_game_2D2:
	note Fs6, 24
	note Gs6, 24
	note A6, 24
	note Cs7, 24
	note A5, 24
	note A5, 24
	note A5, 24
	note A5, 24
	ret
music_surface_full_game_2E3:
	rest 24
	rest 18
	note A6, 30
	note A6, 24
	rest 24
	note A6, 24
	rest 24
	note Gs6, 8
	rest 8
	note Fs6, 8
	note Cs6, 24
	rest 18
	note Cs6, 6
	rest 18
	note Cs6, 6
	rest 18
	note Cs6, 6
	ret
music_surface_full_game_306:
	instrument 14
	transpose 10
	pitch_env 0
	volume 80, 96
	fine_tune 125
	rest 2
music_surface_full_game_313:
	loop_set 1, 2
music_surface_full_game_316:
	vol_env 1
	loop_set 0, 2
music_surface_full_game_31B:
	call music_surface_full_game_23A
	rest 24
	note E6, 8
	rest 8
	note E6, 8
	note B5, 18
	note E6, 6
	note Gs6, 24
	call music_surface_full_game_23A
	rest 18
	note E6, 6
	note A6, 24
	note B6, 24
	note E7, 24
	loop 0, music_surface_full_game_31B
	vol_env 7
	call music_surface_full_game_1FA
	loop 1, music_surface_full_game_316
	call music_surface_full_game_1FA
	jump music_surface_full_game_313
music_surface_full_game_34C:
	transpose 12
	vol_env 2
	pitch_env 0
	fine_tune 0
	volume 48, 48
music_surface_full_game_357:
	loop_set 2, 2
music_surface_full_game_35A:
	loop_set 1, 3
music_surface_full_game_35D:
	call music_surface_full_game_43F
	instrument 18
	volume 53, 0
	note C7, 18
	instrument 5
	volume 0, 112
	note A6, 6
	note A6, 24
	loop 1, music_surface_full_game_35D
	call music_surface_full_game_43F
	instrument 5
	volume 112, 0
	note A6, 8
	note A6, 8
	note A6, 8
	volume 56, 56
	note A6, 18
	volume 0, 112
	note A6, 6
	loop_set 0, 7
music_surface_full_game_38F:
	call music_surface_full_game_430
	loop 0, music_surface_full_game_38F
	instrument 26
	volume 120, 72
	note G6, 8
	note F6, 8
	volume 96, 96
	note E6, 8
	note D6, 8
	volume 72, 120
	note D6, 8
	note C6, 8
	loop_set 0, 6
music_surface_full_game_3B0:
	call music_surface_full_game_430
	loop 0, music_surface_full_game_3B0
	instrument 26
	volume 120, 88
	note G6, 8
	note F6, 8
	volume 104, 104
	note E6, 8
	note D6, 8
	volume 88, 120
	note C6, 8
	note B5, 8
	instrument 5
	volume 72, 72
	note A6, 8
	note A6, 8
	note Gs6, 8
	note A6, 18
	note A6, 6
	loop 2, music_surface_full_game_35A
	loop_set 0, 7
music_surface_full_game_3E4:
	instrument 27
	volume 120, 24
	note E6, 24
	volume 24, 120
	note E6, 24
	loop 0, music_surface_full_game_3E4
	instrument 5
	volume 56, 56
	note A6, 8
	note A6, 8
	note A6, 8
	note A6, 18
	note A6, 6
	loop_set 0, 7
music_surface_full_game_406:
	instrument 27
	volume 120, 24
	note E6, 24
	volume 24, 120
	note E6, 24
	loop 0, music_surface_full_game_406
	instrument 26
	volume 120, 88
	note G6, 8
	note F6, 8
	volume 104, 104
	note E6, 8
	note D6, 8
	volume 88, 120
	note D6, 8
	note D6, 8
	jump music_surface_full_game_357
music_surface_full_game_430:
	volume 120, 72
	instrument 13
	note C6, 24
	volume 72, 120
	instrument 27
	note E6, 24
	ret
music_surface_full_game_43F:
	loop_set 0, 7
music_surface_full_game_442:
	instrument 18
	volume 53, 0
	note C7, 24
	instrument 5
	volume 0, 112
	note A6, 24
	loop 0, music_surface_full_game_442
	ret
music_surface_full_game_end:
