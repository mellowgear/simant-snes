; music_surface_set4 (song $10)  ROM $08:AF06, 1228 bytes. slot $16 of set 4 (not heard)
music_surface_set4:
	.word music_surface_set4_end - music_surface_set4_hdr
music_surface_set4_hdr:
	.word music_surface_set4_0A6 - music_surface_set4_hdr	; track 0 (voice 0)
	.word music_surface_set4_1BD - music_surface_set4_hdr	; track 1 (voice 1)
	.word music_surface_set4_25F - music_surface_set4_hdr	; track 2 (voice 2)
	.word music_surface_set4_370 - music_surface_set4_hdr	; track 3 (voice 3)
	.word music_surface_set4_381 - music_surface_set4_hdr	; track 4 (voice 4)
	.word music_surface_set4_44B - music_surface_set4_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set4_010 - music_surface_set4_hdr	; track 7 (voice 7)
music_surface_set4_010:
	instrument 23
	rest 120
	loop_set 0, 6
music_surface_set4_017:
	transpose -4
	call music_surface_set4_02C
	transpose -1
	call music_surface_set4_02C
	loop 0, music_surface_set4_017
	rest 255
	rest 100
	jump music_surface_set4_010
music_surface_set4_02C:
	volume 0, 0
	vol_slide 28, 127, 127
	note B6, 4
	fine_tune 10
	note B6, 4
	fine_tune 20
	note B6, 4
	fine_tune 30
	note B6, 4
	fine_tune 40
	note B6, 4
	fine_tune 50
	note B6, 4
	fine_tune 60
	note B6, 4
	fine_tune 70
	note B6, 4
	fine_tune 80
	note B6, 4
	fine_tune 90
	note B6, 4
	fine_tune 100
	note B6, 4
	fine_tune 110
	note B6, 4
	fine_tune 120
	note B6, 4
	fine_tune 130
	note B6, 4
	fine_tune 140
	note B6, 4
	fine_tune 150
	note B6, 4
	fine_tune 160
	note B6, 4
	note B6, 4
	note B6, 4
	note B6, 4
	note B6, 4
	note B6, 4
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	vol_slide 50, 8, 8
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	note B6, 5
	rest 48
	ret
music_surface_set4_0A6:
	tempo 100
	player_vol 160
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 10
	volume 120, 39
music_surface_set4_0B5:
	call music_surface_set4_0BB
	jump music_surface_set4_0B5
music_surface_set4_0BB:
	loop_set 1, 2
music_surface_set4_0BE:
	loop_set 0, 2
music_surface_set4_0C1:
	call music_surface_set4_1A4
	vol_env 4
	note A6, 12
	vol_env 8
	note A7, 8
	note A7, 4
	vol_env 1
	note E7, 4
	note E7, 4
	note E7, 4
	vol_env 8
	note Fs7, 8
	note E7, 4
	vol_env 4
	note G6, 12
	vol_env 8
	note G7, 8
	note G7, 4
	vol_env 1
	note D7, 4
	note D7, 4
	note D7, 4
	vol_env 8
	note E7, 8
	note D7, 4
	call music_surface_set4_1A4
	loop 0, music_surface_set4_0C1
	loop_set 0, 2
music_surface_set4_0FE:
	call music_surface_set4_18F
	vol_env 8
	note C8, 12
	note C8, 12
	note C8, 8
	vol_env 1
	note C8, 2
	note D8, 2
	vol_env 8
	note E8, 8
	note E8, 4
	call music_surface_set4_18F
	vol_env 8
	note G7, 12
	note G7, 12
	note G7, 8
	note A7, 4
	note B7, 8
	note D8, 4
	loop 0, music_surface_set4_0FE
	loop 1, music_surface_set4_0BE
	note C8, 12
	note C8, 12
	note C8, 8
	note D8, 4
	note E8, 8
	note G8, 4
	note A7, 12
	note A7, 12
	note A7, 8
	note B7, 4
	note C8, 8
	note Cs8, 4
	note D8, 12
	note D8, 12
	note D8, 8
	note E8, 4
	note F8, 8
	note G8, 4
	note G7, 12
	note G7, 12
	note G7, 8
	note A7, 4
	note B7, 8
	note D8, 4
	note C8, 12
	note C8, 12
	note C8, 8
	note D8, 4
	note E8, 8
	note G8, 4
	note A7, 12
	note A7, 12
	note A7, 8
	note B7, 4
	note C8, 8
	note Cs8, 4
	note F8, 12
	note F8, 12
	note F8, 8
	note E8, 4
	note D8, 8
	note E8, 4
	note C8, 12
	note C8, 12
	note C8, 8
	note C8, 4
	note C8, 8
	note C8, 4
	ret
music_surface_set4_18F:
	vol_env 8
	note A7, 12
	note A7, 12
	note A7, 8
	vol_env 1
	note G7, 2
	note A7, 2
	vol_env 8
	note C8, 8
	note G7, 4
	ret
music_surface_set4_1A4:
	vol_env 4
	note C7, 12
	vol_env 8
	note C8, 8
	note C8, 4
	vol_env 1
	note G7, 4
	note G7, 4
	note G7, 4
	vol_env 8
	note A7, 8
	note G7, 4
	ret
music_surface_set4_1BD:
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose 0
music_surface_set4_1C5:
	loop_set 1, 2
music_surface_set4_1C8:
	loop_set 0, 4
music_surface_set4_1CB:
	call music_surface_set4_246
	volume 104, 104
	instrument 25
	note E6, 8
	note E6, 12
	note E6, 4
	note E6, 8
	volume 88, 88
	instrument 5
	note E6, 2
	note E6, 2
	note E6, 8
	note E6, 4
	loop 0, music_surface_set4_1CB
	loop_set 0, 4
music_surface_set4_1EF:
	call music_surface_set4_246
	volume 72, 72
	instrument 5
	note E6, 12
	note E6, 8
	note E6, 4
	note E6, 8
	volume 104, 104
	instrument 25
	note E6, 2
	note E6, 2
	note E6, 8
	note E6, 4
	loop 0, music_surface_set4_1EF
	loop 1, music_surface_set4_1C8
	loop_set 1, 2
music_surface_set4_217:
	loop_set 0, 7
music_surface_set4_21A:
	volume 104, 104
	instrument 25
	note E6, 8
	note E6, 4
	volume 72, 72
	instrument 5
	note E6, 8
	note E6, 4
	loop 0, music_surface_set4_21A
	volume 80, 80
	note E6, 2
	note E6, 2
	note E6, 4
	note E6, 4
	note E6, 8
	note E6, 4
	loop 1, music_surface_set4_217
	jump music_surface_set4_1C5
music_surface_set4_246:
	instrument 25
	volume 104, 104
	note E6, 12
	note E6, 12
	note E6, 8
	instrument 5
	volume 72, 72
	note E6, 2
	note E6, 2
	note E6, 8
	note E6, 4
	ret
music_surface_set4_25F:
	instrument 24
	pitch_env 0
	transpose -10
	fine_tune 210
music_surface_set4_267:
	volume 87, 87
	loop_set 0, 2
music_surface_set4_26D:
	vol_env 8
	call music_surface_set4_330
	note D7, 4
	note C7, 12
	note E7, 12
	note C7, 24
	call music_surface_set4_330
	note G6, 4
	note A6, 8
	note B6, 4
	note C7, 8
	note D7, 4
	note C7, 24
	transpose 2
	volume 103, 103
	vol_env 4
	note A5, 20
	note E5, 4
	note G5, 8
	note A5, 4
	rest 8
	note C6, 52
	note D5, 8
	note E5, 4
	note F5, 8
	note Fs5, 4
	note G5, 12
	note A5, 12
	note G5, 48
	note A5, 20
	note E5, 4
	note A5, 12
	note B5, 12
	note C6, 48
	transpose -10
	note A6, 4
	note B6, 4
	note C7, 4
	note Cs7, 8
	note D7, 4
	note E7, 4
	note F7, 4
	note Fs7, 4
	note G7, 4
	note E7, 4
	note D7, 4
	vol_env 4
	note C7, 24
	vol_env 1
	note G7, 8
	note F7, 4
	note E7, 8
	note D7, 4
	loop 0, music_surface_set4_26D
	vol_env 4
	volume 95, 95
	call music_surface_set4_351
	note A6, 4
	note D7, 4
	note E7, 4
	note F7, 12
	note G7, 8
	note F7, 4
	note E7, 8
	note D7, 4
	note G6, 4
	note B6, 4
	note C7, 4
	note D7, 4
	note E7, 4
	note F7, 4
	note G7, 24
	call music_surface_set4_351
	note A7, 4
	note G7, 4
	note F7, 4
	note E6, 4
	note D7, 4
	note C7, 4
	note B6, 4
	note A6, 4
	note G6, 4
	note F6, 4
	note E7, 4
	note D7, 4
	note C6, 4
	note E6, 4
	note G6, 4
	note B6, 4
	note C7, 4
	note D7, 4
	note C7, 24
	jump music_surface_set4_267
music_surface_set4_330:
	note C7, 12
	note C7, 12
	note C7, 8
	note E7, 4
	note D7, 8
	note C7, 4
	note A6, 12
	note A6, 12
	note A6, 24
	note G6, 8
	note A6, 4
	note B6, 8
	note C7, 4
	note D7, 8
	note E7, 4
	note F7, 8
	ret
music_surface_set4_351:
	note G6, 4
	note C7, 4
	note D7, 4
	note E7, 12
	note F7, 8
	note E7, 4
	note D7, 8
	note C7, 4
	note B6, 4
	note A6, 4
	note G6, 4
	note F7, 4
	note E7, 4
	note D7, 4
	note A6, 24
	ret
music_surface_set4_370:
	instrument 7
	transpose -10
	pitch_env 0
	volume 32, 48
	fine_tune 215
music_surface_set4_37B:
	call music_surface_set4_0BB
	jump music_surface_set4_37B
music_surface_set4_381:
	instrument 24
	pitch_env 0
	fine_tune 210
music_surface_set4_387:
	transpose 2
	volume 71, 71
	loop_set 1, 2
music_surface_set4_38F:
	vol_env 1
	loop_set 0, 2
music_surface_set4_394:
	note C7, 12
	note C7, 12
	note C7, 12
	note C7, 12
	note A6, 12
	note A6, 12
	note A6, 12
	note A6, 12
	note G6, 12
	note G6, 12
	note G6, 12
	note G6, 12
	note C7, 12
	note C7, 12
	note C7, 12
	note C7, 12
	loop 0, music_surface_set4_394
	transpose -10
	vol_env 8
	note A6, 12
	note A6, 12
	note A6, 12
	note A6, 12
	note C7, 12
	note E7, 8
	note F7, 4
	note G7, 12
	note G7, 12
	note G6, 48
	note G6, 8
	note A6, 4
	note B6, 8
	note C7, 4
	note D7, 8
	note E7, 4
	note F7, 8
	note D7, 4
	volume 103, 103
	note A6, 12
	note A6, 12
	note A6, 12
	note A6, 12
	note C7, 12
	note E7, 8
	note F7, 4
	vol_env 4
	note G7, 24
	vol_env 0
	note A6, 24
	note F6, 24
	note G6, 48
	loop 1, music_surface_set4_38F
	vol_env 8
	transpose 2
	volume 63, 63
	note C7, 12
	note E7, 12
	note G6, 12
	note C7, 12
	note D7, 12
	note F7, 12
	note A6, 12
	note D7, 12
	note F7, 12
	note D7, 12
	note A6, 12
	note F7, 12
	note E7, 12
	note C7, 12
	note G6, 12
	note G7, 12
	note C7, 12
	note E7, 12
	note G6, 12
	note C7, 12
	note D7, 12
	note F7, 12
	note A6, 12
	note D7, 12
	note F7, 12
	note E7, 12
	note D7, 12
	note C7, 12
	note G6, 12
	note C7, 12
	note E7, 12
	note C7, 12
	jump music_surface_set4_387
music_surface_set4_44B:
	instrument 26
	pitch_env 0
	volume 127, 127
	fine_tune 255
	transpose -18
	vol_env 1
music_surface_set4_458:
	loop_set 1, 2
music_surface_set4_45B:
	loop_set 0, 2
music_surface_set4_45E:
	call music_surface_set4_4A0
	call music_surface_set4_4AB
	call music_surface_set4_4B6
	call music_surface_set4_4A0
	loop 0, music_surface_set4_45E
	loop_set 0, 2
music_surface_set4_471:
	call music_surface_set4_4AB
	call music_surface_set4_4A0
	call music_surface_set4_4AB
	call music_surface_set4_4B6
	loop 0, music_surface_set4_471
	loop 1, music_surface_set4_45B
	call music_surface_set4_4A0
	call music_surface_set4_4AB
	call music_surface_set4_4C1
	call music_surface_set4_4B6
	call music_surface_set4_4A0
	call music_surface_set4_4AB
	call music_surface_set4_4C1
	call music_surface_set4_4A0
	jump music_surface_set4_458
music_surface_set4_4A0:
	rest 12
	note C8, 8
	note C8, 4
	rest 12
	note C8, 12
	ret
music_surface_set4_4AB:
	rest 12
	note A7, 8
	note A7, 4
	rest 12
	note A7, 12
	ret
music_surface_set4_4B6:
	rest 12
	note G7, 8
	note G7, 4
	rest 12
	note G7, 12
	ret
music_surface_set4_4C1:
	rest 12
	note D8, 8
	note D8, 4
	rest 12
	note D8, 12
	ret
music_surface_set4_end:
