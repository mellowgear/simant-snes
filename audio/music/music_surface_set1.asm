; music_surface_set1 (song $0D)  ROM $08:8C2C, 1494 bytes. slot $16 of set 1: yard (surface) theme, per-scenario variant (not heard)
music_surface_set1:
	.word music_surface_set1_end - music_surface_set1_hdr
music_surface_set1_hdr:
	.word music_surface_set1_0B3 - music_surface_set1_hdr	; track 0 (voice 0)
	.word music_surface_set1_1E3 - music_surface_set1_hdr	; track 1 (voice 1)
	.word music_surface_set1_264 - music_surface_set1_hdr	; track 2 (voice 2)
	.word music_surface_set1_32B - music_surface_set1_hdr	; track 3 (voice 3)
	.word music_surface_set1_3E4 - music_surface_set1_hdr	; track 4 (voice 4)
	.word music_surface_set1_50A - music_surface_set1_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set1_010 - music_surface_set1_hdr	; track 7 (voice 7)
music_surface_set1_010:
	vol_env 2
	instrument 0
	rest 7
	volume 0, 0
music_surface_set1_019:
	transpose 0
	vol_slide 96, 127, 15
	call music_surface_set1_08E
	transpose -1
	vol_slide 96, 103, 0
	call music_surface_set1_08E
	vol_slide 96, 87, 0
	call music_surface_set1_08E
	transpose 0
	vol_slide 96, 103, 23
	call music_surface_set1_08E
	transpose -1
	vol_slide 192, 87, 0
	call music_surface_set1_08E
	transpose 0
	call music_surface_set1_08E
	transpose 1
	vol_slide 192, 71, 0
	call music_surface_set1_08E
	transpose 0
	vol_slide 96, 71, 71
	call music_surface_set1_08E
	transpose -1
	vol_slide 96, 23, 87
	call music_surface_set1_08E
	vol_slide 96, 0, 87
	call music_surface_set1_08E
	transpose 0
	vol_slide 96, 23, 103
	call music_surface_set1_08E
	transpose -1
	vol_slide 192, 0, 87
	call music_surface_set1_08E
	transpose 0
	call music_surface_set1_08E
	transpose 1
	vol_slide 192, 0, 71
	call music_surface_set1_08E
	jump music_surface_set1_019
music_surface_set1_08E:
	fine_tune 0
	note C7, 7
	note A6, 6
	note G6, 5
	note Gs6, 6
	note A6, 6
	note B6, 5
	note C7, 5
	note B6, 6
	note A6, 6
	note C7, 5
	note G6, 5
	note Gs6, 6
	note C7, 6
	note A6, 6
	note C7, 5
	note A6, 6
	note C7, 5
	ret
music_surface_set1_0B3:
	tempo 63
	player_vol 176
music_surface_set1_0B7:
	loop_set 1, 2
music_surface_set1_0BA:
	instrument 7
	transpose 2
	vol_env 2
	pitch_env 0
	volume 72, 72
	fine_tune 215
	loop_set 0, 2
music_surface_set1_0CA:
	call music_surface_set1_165
	note D7, 3
	note Cs7, 3
	note B6, 3
	note A6, 3
	note Gs6, 3
	note A6, 3
	note B6, 3
	note E6, 3
	rest 24
	call music_surface_set1_165
	note D7, 3
	note Cs7, 3
	note B6, 3
	note A6, 3
	note Gs6, 3
	note A6, 3
	note B6, 3
	vol_env 4
	note A6, 3
	rest 24
	loop 0, music_surface_set1_0CA
	instrument 23
	transpose 6
	vol_env 1
	fine_tune 255
	call music_surface_set1_17C
	rest 3
	note D7, 3
	note Cs7, 3
	note B6, 3
	note A6, 3
	note Gs6, 3
	note Fs6, 3
	note A6, 3
	note E7, 3
	note E7, 3
	note E7, 3
	note E7, 3
	rest 12
	call music_surface_set1_17C
	rest 3
	note B6, 3
	note A6, 3
	note Gs6, 3
	note Fs6, 3
	note E6, 3
	note Ds6, 3
	note Cs6, 3
	note E7, 3
	note E7, 3
	note Fs7, 3
	note E7, 3
	rest 3
	note E6, 3
	note Fs6, 3
	note Gs6, 3
	loop 1, music_surface_set1_0BA
	call music_surface_set1_1C4
	rest 3
	note A6, 3
	rest 3
	note A6, 3
	call music_surface_set1_1C4
	instrument 16
	vol_env 1
	note C7, 3
	vol_env 4
	note C7, 6
	vol_env 1
	note C7, 3
	jump music_surface_set1_0B7
music_surface_set1_165:
	vol_env 1
	rest 6
	note E7, 3
	note Cs7, 3
	note Fs7, 6
	note E7, 6
	note Fs6, 3
	note A6, 3
	note B6, 3
	note A6, 3
	rest 12
	ret
music_surface_set1_17C:
	rest 3
	note D6, 3
	note Fs6, 3
	note Gs6, 3
	note D7, 9
	note Cs7, 3
	rest 3
	note A6, 3
	note A6, 3
	note A6, 3
	rest 12
	ret
music_surface_set1_193:
	note A6, 3
	note A6, 3
	note A6, 3
	note Cs7, 3
	rest 3
	note B6, 3
	note Cs7, 3
	note A6, 3
	note B6, 3
	note B6, 3
	note B6, 3
	note D7, 3
	rest 3
	note E7, 3
	note D7, 3
	note Cs7, 3
	note E6, 3
	note E6, 3
	note Gs6, 3
	note B6, 3
	rest 3
	note B6, 3
	note Cs7, 3
	note B6, 3
	ret
music_surface_set1_1C4:
	call music_surface_set1_193
	note A6, 3
	note A6, 3
	note B6, 3
	note Cs7, 3
	rest 3
	note E6, 3
	note Fs6, 3
	note Gs6, 3
	call music_surface_set1_193
	note E6, 3
	note Fs6, 3
	note Gs6, 3
	note A6, 3
	ret
music_surface_set1_1E3:
	instrument 14
	pitch_env 0
	fine_tune 125
music_surface_set1_1E9:
	transpose -7
	vol_env 1
	loop_set 1, 2
music_surface_set1_1F0:
	loop_set 0, 2
music_surface_set1_1F3:
	volume 72, 88
	call music_surface_set1_2F6
	loop 0, music_surface_set1_1F3
	volume 80, 96
	loop_set 0, 3
music_surface_set1_203:
	rest 6
	note A8, 3
	note A8, 3
	rest 6
	note A8, 6
	rest 6
	note A8, 3
	note A8, 3
	rest 6
	note A8, 6
	loop 0, music_surface_set1_203
	rest 3
	note B8, 3
	rest 3
	note B8, 3
	rest 3
	note Cs9, 3
	rest 3
	note D9, 3
	volume 88, 104
	rest 3
	note B7, 3
	rest 3
	note B7, 3
	rest 3
	note B7, 3
	rest 3
	note B7, 3
	loop 1, music_surface_set1_1F0
	transpose 22
	volume 88, 88
	vol_env 4
	call music_surface_set1_1C4
	rest 3
	note A6, 3
	rest 3
	note A6, 3
	call music_surface_set1_1C4
	transpose -2
	rest 3
	note A8, 3
	rest 3
	note A8, 3
	jump music_surface_set1_1E9
music_surface_set1_264:
	instrument 14
	transpose -2
	vol_env 1
	pitch_env 0
	fine_tune 125
	loop_set 1, 2
music_surface_set1_271:
	loop_set 0, 2
music_surface_set1_274:
	volume 72, 88
	call music_surface_set1_2F6
	loop 0, music_surface_set1_274
	volume 80, 96
	loop_set 0, 3
music_surface_set1_284:
	rest 6
	note D9, 3
	note D9, 3
	rest 6
	note D9, 6
	rest 6
	note E8, 3
	note E8, 3
	rest 6
	note E8, 6
	loop 0, music_surface_set1_284
	rest 3
	note Gs8, 3
	rest 3
	note Gs8, 3
	rest 3
	note Gs8, 3
	rest 3
	note A8, 3
	volume 88, 104
	rest 3
	note E8, 3
	rest 3
	note E8, 3
	rest 3
	note E8, 3
	rest 3
	note E8, 3
	loop 1, music_surface_set1_271
	transpose 10
	volume 88, 88
	vol_env 4
	call music_surface_set1_1C4
	instrument 16
	vol_env 4
	note E7, 12
	instrument 19
	vol_env 1
	pitch_env 0
	transpose 0
	fine_tune 210
	call music_surface_set1_1C4
	rest 3
	note A7, 3
	rest 3
	note A7, 3
	jump music_surface_set1_264
music_surface_set1_2EB:
	rest 6
	note A8, 3
	note A8, 3
	rest 6
	note A8, 6
	ret
music_surface_set1_2F6:
	call music_surface_set1_2EB
	call music_surface_set1_2EB
	rest 6
	note E8, 3
	note E8, 3
	rest 6
	note Cs8, 6
	rest 6
	note B8, 3
	note B8, 3
	rest 6
	note B8, 6
	call music_surface_set1_2EB
	call music_surface_set1_2EB
	rest 6
	note Fs8, 3
	note Fs8, 3
	rest 6
	note B8, 6
	rest 6
	note A8, 3
	note A8, 3
	rest 6
	note A8, 6
	ret
music_surface_set1_32B:
	instrument 17
	pitch_env 0
	fine_tune 175
	vol_env 4
music_surface_set1_333:
	volume 112, 96
	loop_set 1, 2
music_surface_set1_339:
	loop_set 0, 2
music_surface_set1_33C:
	transpose 11
	call music_surface_set1_3C3
	call music_surface_set1_3CE
	transpose 23
	call music_surface_set1_3D9
	transpose 11
	rest 6
	note A6, 3
	note Cs6, 3
	note B6, 9
	note E6, 3
	call music_surface_set1_3C3
	call music_surface_set1_3CE
	transpose 23
	call music_surface_set1_3D9
	transpose 11
	rest 6
	note A5, 3
	note A5, 3
	note Cs6, 9
	note A5, 3
	loop 0, music_surface_set1_33C
	call music_surface_set1_3CE
	call music_surface_set1_3C3
	call music_surface_set1_3CE
	call music_surface_set1_3C3
	call music_surface_set1_3CE
	call music_surface_set1_3C3
	rest 3
	note B5, 3
	note B5, 3
	note B5, 3
	rest 3
	note B5, 3
	note B5, 3
	note B5, 3
	note E6, 3
	note E6, 3
	note Gs6, 3
	note Gs6, 3
	note A6, 3
	note A6, 3
	note B6, 3
	note B6, 3
	loop 1, music_surface_set1_339
	volume 104, 104
	loop_set 0, 4
music_surface_set1_3AC:
	call music_surface_set1_3C3
	call music_surface_set1_3CE
	transpose 23
	call music_surface_set1_3D9
	transpose 11
	call music_surface_set1_3C3
	loop 0, music_surface_set1_3AC
	jump music_surface_set1_333
music_surface_set1_3C3:
	rest 6
	note A5, 3
	note A5, 3
	note Cs6, 9
	note E6, 3
	ret
music_surface_set1_3CE:
	rest 6
	note D6, 3
	note D6, 3
	note Fs6, 9
	note A6, 3
	ret
music_surface_set1_3D9:
	rest 6
	note E5, 3
	note E5, 3
	note Gs5, 9
	note B5, 3
	ret
music_surface_set1_3E4:
	transpose 12
	vol_env 1
	pitch_env 0
	fine_tune 0
music_surface_set1_3EC:
	loop_set 2, 2
music_surface_set1_3EF:
	loop_set 1, 2
music_surface_set1_3F2:
	loop_set 0, 3
music_surface_set1_3F5:
	call music_surface_set1_4CA
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	loop 0, music_surface_set1_3F5
	call music_surface_set1_4CA
	instrument 5
	volume 16, 127
	note D6, 3
	note D6, 3
	note D6, 3
	note C6, 3
	loop 1, music_surface_set1_3F2
	loop_set 0, 4
music_surface_set1_421:
	instrument 18
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	instrument 5
	volume 16, 96
	note E6, 3
	instrument 18
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	instrument 21
	volume 16, 96
	note A6, 3
	note A6, 3
	note A6, 3
	instrument 5
	note E6, 3
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	loop 0, music_surface_set1_421
	loop 2, music_surface_set1_3EF
	loop_set 0, 14
music_surface_set1_46E:
	volume 72, 120
	instrument 25
	note C6, 3
	note E6, 3
	note E6, 3
	instrument 22
	volume 0, 112
	note A6, 3
	instrument 25
	volume 72, 120
	note C6, 3
	note C6, 3
	instrument 22
	volume 0, 112
	note A6, 3
	instrument 18
	volume 26, 26
	note C7, 3
	loop 0, music_surface_set1_46E
	instrument 22
	volume 0, 112
	note A6, 3
	note A6, 3
	note A6, 3
	note A6, 3
	instrument 6
	volume 120, 72
	note C7, 3
	note C7, 3
	note A6, 3
	note A6, 3
	volume 96, 96
	note G7, 3
	note E7, 3
	note C7, 3
	note A6, 3
	volume 72, 120
	note C7, 6
	note A6, 6
	jump music_surface_set1_3EC
music_surface_set1_4CA:
	instrument 18
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	instrument 5
	volume 0, 112
	note E6, 3
	instrument 18
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	instrument 5
	volume 0, 112
	note E6, 3
	note E6, 3
	instrument 15
	volume 0, 112
	note C6, 3
	note C6, 3
	instrument 18
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	ret
music_surface_set1_50A:
	transpose 12
	vol_env 2
	pitch_env 0
	fine_tune 0
	volume 64, 0
music_surface_set1_515:
	loop_set 1, 2
music_surface_set1_518:
	loop_set 0, 4
music_surface_set1_51B:
	call music_surface_set1_5AD
	instrument 24
	note E6, 1
	note E6, 1
	note Ds6, 1
	note D6, 3
	note D6, 3
	note C6, 3
	call music_surface_set1_5AD
	instrument 13
	volume 120, 40
	note E6, 3
	note E6, 3
	note E6, 3
	note E6, 3
	loop 0, music_surface_set1_51B
	loop_set 0, 8
music_surface_set1_543:
	instrument 25
	note C7, 3
	note A6, 3
	note A6, 3
	instrument 24
	note C7, 3
	instrument 25
	note C7, 3
	note A6, 3
	instrument 24
	note C7, 3
	note C7, 3
	loop 0, music_surface_set1_543
	loop 1, music_surface_set1_518
	loop_set 1, 4
music_surface_set1_566:
	loop_set 0, 3
music_surface_set1_569:
	volume 120, 40
	instrument 13
	note C6, 6
	volume 120, 80
	instrument 26
	note E6, 3
	note E6, 3
	volume 120, 40
	instrument 13
	note C6, 6
	volume 120, 80
	instrument 26
	note E6, 6
	loop 0, music_surface_set1_569
	instrument 24
	note E6, 1
	note E6, 1
	note Ds6, 1
	note D6, 3
	note D6, 3
	note C6, 3
	instrument 5
	volume 112, 0
	note E6, 3
	note E6, 3
	note E6, 3
	note E6, 3
	loop 1, music_surface_set1_566
	jump music_surface_set1_515
music_surface_set1_5AD:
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
music_surface_set1_end:
