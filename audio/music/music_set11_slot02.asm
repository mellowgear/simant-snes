; music_set11_slot02 (song $32)  ROM $08:DF25, 2646 bytes. set 11 slot $02; 8 tracks, uses all 24 instruments (ending/demo?); not heard
music_set11_slot02:
	.word music_set11_slot02_end - music_set11_slot02_hdr
music_set11_slot02_hdr:
	.word music_set11_slot02_010 - music_set11_slot02_hdr	; track 0 (voice 0)
	.word music_set11_slot02_0D0 - music_set11_slot02_hdr	; track 1 (voice 1)
	.word music_set11_slot02_17A - music_set11_slot02_hdr	; track 2 (voice 2)
	.word music_set11_slot02_229 - music_set11_slot02_hdr	; track 3 (voice 3)
	.word music_set11_slot02_3A9 - music_set11_slot02_hdr	; track 4 (voice 4)
	.word music_set11_slot02_529 - music_set11_slot02_hdr	; track 5 (voice 5)
	.word music_set11_slot02_554 - music_set11_slot02_hdr	; track 6 (voice 6)
	.word music_set11_slot02_707 - music_set11_slot02_hdr	; track 7 (voice 7)
music_set11_slot02_010:
	tempo 200
	player_vol 160
	rest 48
	player_vol 255
music_set11_slot02_018:
	instrument 8
	transpose -5
	vol_env 8
	pitch_env 0
	volume 24, 24
	fine_tune 205
	loop_set 1, 2
music_set11_slot02_028:
	loop_set 0, 4
music_set11_slot02_02B:
	call music_set11_slot02_062
	loop 0, music_set11_slot02_02B
	loop_set 0, 2
music_set11_slot02_035:
	call music_set11_slot02_06F
	loop 0, music_set11_slot02_035
	loop 1, music_set11_slot02_028
	instrument 6
	fine_tune 125
	transpose -2
	call music_set11_slot02_06F
	call music_set11_slot02_091
	call music_set11_slot02_0BB
	call music_set11_slot02_0A6
	call music_set11_slot02_0A6
	loop_set 0, 4
music_set11_slot02_058:
	call music_set11_slot02_062
	loop 0, music_set11_slot02_058
	jump music_set11_slot02_018
music_set11_slot02_062:
	call music_set11_slot02_07C
	call music_set11_slot02_091
	call music_set11_slot02_0A6
	call music_set11_slot02_07C
	ret
music_set11_slot02_06F:
	call music_set11_slot02_091
	call music_set11_slot02_07C
	call music_set11_slot02_0A6
	call music_set11_slot02_07C
	ret
music_set11_slot02_07C:
	note Fs8, 12
	note Fs8, 18
	note Fs8, 6
	note Fs8, 6
	note Fs8, 12
	note Fs8, 6
	note G8, 6
	note G8, 6
	note Fs8, 12
	note Fs8, 12
	ret
music_set11_slot02_091:
	note G8, 12
	note G8, 18
	note G8, 6
	note G8, 6
	note G8, 12
	note A8, 6
	note A8, 6
	note A8, 6
	note G8, 12
	note G8, 12
	ret
music_set11_slot02_0A6:
	note Cs8, 12
	note Cs8, 18
	note Cs8, 6
	note Cs8, 6
	note Cs8, 12
	note A8, 6
	note A8, 6
	note A8, 6
	note A8, 12
	note A8, 12
	ret
music_set11_slot02_0BB:
	note B8, 12
	note B8, 18
	note B8, 6
	note B8, 6
	note B8, 12
	note B8, 6
	note B8, 6
	note B8, 6
	note B8, 12
	note B8, 12
	ret
music_set11_slot02_0D0:
	rest 48
music_set11_slot02_0D2:
	instrument 8
	transpose -5
	vol_env 8
	pitch_env 0
	volume 24, 24
	fine_tune 205
	loop_set 1, 2
music_set11_slot02_0E2:
	loop_set 0, 4
music_set11_slot02_0E5:
	call music_set11_slot02_12E
	loop 0, music_set11_slot02_0E5
	loop_set 0, 2
music_set11_slot02_0EF:
	call music_set11_slot02_150
	call music_set11_slot02_13B
	call music_set11_slot02_165
	call music_set11_slot02_13B
	loop 0, music_set11_slot02_0EF
	loop 1, music_set11_slot02_0E2
	instrument 6
	fine_tune 125
	transpose 10
	call music_set11_slot02_150
	call music_set11_slot02_13B
	call music_set11_slot02_165
	call music_set11_slot02_0A6
	call music_set11_slot02_150
	call music_set11_slot02_07C
	call music_set11_slot02_165
	call music_set11_slot02_165
	loop_set 0, 4
music_set11_slot02_124:
	call music_set11_slot02_12E
	loop 0, music_set11_slot02_124
	jump music_set11_slot02_0D2
music_set11_slot02_12E:
	call music_set11_slot02_13B
	call music_set11_slot02_150
	call music_set11_slot02_165
	call music_set11_slot02_13B
	ret
music_set11_slot02_13B:
	note D8, 12
	note D8, 18
	note D8, 6
	note D8, 6
	note D8, 12
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 12
	note D8, 12
	ret
music_set11_slot02_150:
	note B7, 12
	note B7, 18
	note B7, 6
	note B7, 6
	note B7, 12
	note B7, 6
	note B7, 6
	note B7, 6
	note B7, 12
	note B7, 12
	ret
music_set11_slot02_165:
	note E8, 12
	note E8, 18
	note E8, 6
	note E8, 6
	note E8, 12
	note E8, 6
	note E8, 6
	note E8, 6
	note E8, 12
	note E8, 12
	ret
music_set11_slot02_17A:
	rest 48
music_set11_slot02_17C:
	instrument 8
	transpose -5
	vol_env 8
	pitch_env 0
	volume 24, 24
	fine_tune 205
	loop_set 1, 2
music_set11_slot02_18C:
	loop_set 0, 4
music_set11_slot02_18F:
	call music_set11_slot02_1EA
	call music_set11_slot02_1FF
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	loop 0, music_set11_slot02_18F
	loop_set 0, 2
music_set11_slot02_1A2:
	call music_set11_slot02_1FF
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	loop 0, music_set11_slot02_1A2
	loop 1, music_set11_slot02_18C
	instrument 6
	fine_tune 125
	transpose 10
	call music_set11_slot02_1FF
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	call music_set11_slot02_214
	call music_set11_slot02_1FF
	call music_set11_slot02_13B
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	loop_set 0, 4
music_set11_slot02_1D7:
	call music_set11_slot02_1EA
	call music_set11_slot02_1FF
	call music_set11_slot02_1EA
	call music_set11_slot02_1EA
	loop 0, music_set11_slot02_1D7
	jump music_set11_slot02_17C
music_set11_slot02_1EA:
	note A7, 12
	note A7, 18
	note A7, 6
	note A7, 6
	note A7, 12
	note A7, 6
	note A7, 6
	note A7, 6
	note A7, 12
	note A7, 12
	ret
music_set11_slot02_1FF:
	note G7, 12
	note G7, 18
	note G7, 6
	note G7, 6
	note G7, 12
	note G7, 6
	note G7, 6
	note G7, 6
	note G7, 12
	note G7, 12
	ret
music_set11_slot02_214:
	note As7, 12
	note As7, 18
	note As7, 6
	note As7, 6
	note As7, 12
	note As7, 6
	note As7, 6
	note As7, 6
	note As7, 12
	note As7, 12
	ret
music_set11_slot02_229:
	volume 127, 127
	instrument 7
	pitch_env 0
	fine_tune 175
	transpose 11
	vol_env 4
	note D6, 12
	note D6, 12
	note Fs6, 6
	note G6, 12
	note A6, 6
music_set11_slot02_240:
	volume 56, 56
	instrument 7
	pitch_env 0
	fine_tune 175
	transpose 11
	vol_env 4
	loop_set 1, 2
music_set11_slot02_250:
	loop_set 0, 4
music_set11_slot02_253:
	note D6, 24
	note A5, 24
	note D6, 24
	note A5, 24
	note B5, 24
	note G5, 24
	note B5, 24
	note G5, 24
	note Cs6, 24
	note A5, 24
	note Cs6, 24
	note A5, 24
	note D6, 24
	note A5, 24
	note D6, 24
	note A5, 24
	loop 0, music_set11_slot02_253
	loop_set 0, 2
music_set11_slot02_27A:
	note B5, 24
	note G5, 24
	note B5, 12
	note B5, 12
	note G5, 12
	note G5, 12
	call music_set11_slot02_383
	note Cs6, 24
	note A5, 24
	note Cs6, 12
	note Cs6, 12
	note A5, 12
	note A5, 12
	call music_set11_slot02_383
	loop 0, music_set11_slot02_27A
	loop 1, music_set11_slot02_250
	instrument 8
	transpose 7
	vol_env 8
	pitch_env 0
	volume 64, 64
	fine_tune 205
	call music_set11_slot02_390
	call music_set11_slot02_37C
	note Fs6, 12
	note Fs6, 6
	note Fs6, 6
	note A6, 12
	note A6, 6
	note A6, 6
	call music_set11_slot02_37C
	call music_set11_slot02_375
	note Cs6, 12
	note Cs6, 6
	note Cs6, 6
	note E6, 12
	note E6, 6
	note E6, 6
	call music_set11_slot02_375
	note Fs5, 12
	note Fs5, 6
	note Fs5, 6
	note As5, 12
	note As5, 6
	note As5, 6
	note Cs6, 12
	note Cs6, 6
	note Cs6, 6
	note Fs6, 12
	note Fs6, 6
	note Fs6, 6
	call music_set11_slot02_390
	note B5, 12
	note B5, 6
	note B5, 6
	call music_set11_slot02_37C
	note Fs6, 12
	note Fs6, 6
	note Fs6, 6
	note B6, 12
	note B6, 6
	note B6, 6
	call music_set11_slot02_375
	note Cs6, 12
	note Cs6, 6
	note Cs6, 6
	call music_set11_slot02_37C
	note Ds6, 12
	note Ds6, 6
	note Ds6, 6
	note E6, 12
	note E6, 6
	note E6, 6
	note Fs6, 12
	note Fs6, 6
	note Fs6, 6
	note G6, 12
	note G6, 6
	note G6, 6
	note A6, 12
	note A6, 6
	note A6, 6
	loop_set 1, 4
music_set11_slot02_331:
	loop_set 0, 2
music_set11_slot02_334:
	call music_set11_slot02_37C
	call music_set11_slot02_375
	loop 0, music_set11_slot02_334
	loop_set 0, 2
music_set11_slot02_341:
	note B5, 12
	note B5, 6
	note B5, 6
	note G5, 12
	note G5, 6
	note G5, 6
	loop 0, music_set11_slot02_341
	loop_set 0, 2
music_set11_slot02_354:
	note Cs6, 12
	note Cs6, 6
	note Cs6, 6
	call music_set11_slot02_375
	loop 0, music_set11_slot02_354
	loop_set 0, 2
music_set11_slot02_364:
	call music_set11_slot02_37C
	call music_set11_slot02_375
	loop 0, music_set11_slot02_364
	loop 1, music_set11_slot02_331
	jump music_set11_slot02_240
music_set11_slot02_375:
	note A5, 12
	note A5, 6
	note A5, 6
	ret
music_set11_slot02_37C:
	note D6, 12
	note D6, 6
	note D6, 6
	ret
music_set11_slot02_383:
	note D6, 24
	note A5, 24
	note D6, 12
	note D6, 12
	note A5, 12
	note A5, 12
	ret
music_set11_slot02_390:
	note G5, 12
	note G5, 6
	note G5, 6
	note B5, 12
	note B5, 6
	note B5, 6
	note D6, 12
	note D6, 6
	note D6, 6
	note G5, 12
	note G5, 6
	note G5, 6
	ret
music_set11_slot02_3A9:
	instrument 1
	fine_tune 10
	volume 127, 127
	pitch_env 0
	rest 48
music_set11_slot02_3B4:
	transpose -33
	call music_set11_slot02_3CE
	note D7, 96
	call music_set11_slot02_3CE
	note D7, 96
	transpose -21
	call music_set11_slot02_42B
	call music_set11_slot02_48C
	call music_set11_slot02_48C
	jump music_set11_slot02_3B4
music_set11_slot02_3CE:
	vol_env 4
	call music_set11_slot02_4EC
	note D8, 96
	call music_set11_slot02_4EC
	note D8, 72
	note D8, 18
	note Cs8, 6
	note B7, 12
	note G7, 60
	note A7, 18
	note B7, 6
	note A7, 12
	note Fs7, 84
	note A6, 6
	note Cs7, 6
	note D7, 6
	note E7, 6
	note Fs7, 6
	note G7, 6
	note A7, 6
	note B7, 6
	note Cs8, 6
	note D8, 6
	note E8, 6
	note Fs8, 6
	note G8, 6
	note Fs8, 6
	note E8, 6
	note D8, 6
	note Fs8, 12
	note A8, 60
	note D8, 18
	note Cs8, 6
	note B7, 12
	note G7, 60
	note A7, 18
	note B7, 6
	note A7, 12
	note Fs7, 84
	note E7, 12
	note E7, 24
	note Fs7, 12
	note G7, 24
	note Fs7, 18
	note E7, 6
	ret
music_set11_slot02_42B:
	vol_env 4
	note G7, 24
	note B7, 24
	vol_env 8
	note D8, 48
	vol_env 4
	note Fs7, 24
	note A7, 24
	vol_env 8
	note D8, 48
	vol_env 4
	note E7, 12
	note Fs7, 12
	note G7, 12
	note A7, 12
	note B7, 12
	note Cs8, 12
	note D8, 12
	note E8, 12
	note Fs7, 12
	note G7, 12
	note A7, 12
	note B7, 12
	vol_env 8
	note A7, 48
	vol_env 4
	note G7, 24
	note B7, 24
	vol_env 8
	note D8, 48
	vol_env 4
	note Fs7, 24
	note A7, 24
	vol_env 8
	note D8, 48
	note E8, 12
	note Fs8, 12
	note E8, 24
	note D8, 12
	note Cs8, 12
	note B7, 12
	note A7, 12
	note G7, 24
	note Fs7, 24
	note E7, 12
	note D7, 12
	note Cs7, 12
	note E7, 12
	ret
music_set11_slot02_48C:
	call music_set11_slot02_4CD
	vol_env 8
	note E7, 6
	note Fs7, 6
	note G7, 6
	note A7, 6
	note E7, 36
	note Fs7, 6
	note G7, 6
	note A7, 12
	note B7, 6
	vol_env 1
	note Cs8, 6
	note D8, 6
	note E8, 6
	note D8, 6
	note E8, 6
	note Fs8, 72
	call music_set11_slot02_4CD
	note Fs7, 12
	note E7, 12
	note D8, 6
	note Cs8, 12
	note B7, 6
	note Cs8, 12
	note D8, 12
	note Fs8, 6
	note E8, 6
	note D8, 6
	note Cs8, 6
	note D8, 96
	ret
music_set11_slot02_4CD:
	vol_env 8
	note D7, 6
	note E7, 6
	note Fs7, 6
	note G7, 6
	note A7, 36
	note B7, 6
	vol_env 1
	note Cs8, 6
	note D8, 12
	note E8, 6
	note Fs8, 6
	note G8, 6
	note Fs8, 6
	note G8, 84
	ret
music_set11_slot02_4EC:
	note A7, 12
	note D8, 24
	note E8, 12
	note Fs8, 24
	note E8, 18
	note Fs8, 6
	note G8, 12
	note B7, 84
	note E7, 12
	note A7, 24
	note Cs8, 12
	note E8, 24
	note D8, 18
	note E8, 6
	note Fs8, 12
	note A8, 84
	note A7, 12
	note D8, 24
	note E8, 12
	note Fs8, 24
	note E8, 18
	note Fs8, 6
	note G8, 12
	note B7, 84
	note Cs8, 12
	note Cs8, 24
	note D8, 12
	note E8, 24
	note D8, 18
	note Cs8, 6
	ret
music_set11_slot02_529:
	instrument 1
	volume 127, 127
	pitch_env 0
	rest 48
music_set11_slot02_532:
	transpose -38
	fine_tune 10
	call music_set11_slot02_3CE
	note D7, 99
	transpose -33
	fine_tune 200
	call music_set11_slot02_3CE
	note D7, 93
	transpose -21
	fine_tune 200
	call music_set11_slot02_42B
	call music_set11_slot02_48C
	call music_set11_slot02_48C
	jump music_set11_slot02_532
music_set11_slot02_554:
	volume 40, 40
	instrument 14
	note E7, 24
	note E7, 24
music_set11_slot02_55D:
	loop_set 2, 2
music_set11_slot02_560:
	loop_set 1, 2
music_set11_slot02_563:
	instrument 16
	transpose -1
	vol_env 4
	pitch_env 0
	fine_tune 210
	volume 56, 56
	note D7, 24
	note A6, 24
	note Fs7, 24
	note D7, 24
	volume 40, 40
	vol_env 8
	loop_set 0, 6
music_set11_slot02_580:
	note G8, 6
	note Fs8, 6
	loop 0, music_set11_slot02_580
	vol_env 4
	note G8, 24
	vol_env 4
	volume 56, 56
	note Cs7, 24
	note A6, 24
	note E7, 24
	note A6, 24
	instrument 17
	transpose -1
	pitch_env 0
	fine_tune 235
	volume 16, 16
	vol_env 8
	note A7, 6
	note B7, 6
	note Cs8, 6
	note D8, 6
	note E8, 6
	note Fs8, 6
	note G8, 6
	note Gs8, 6
	note Fs8, 6
	note D8, 6
	note B8, 6
	note A8, 6
	note G8, 6
	note Fs8, 6
	note E8, 6
	note Cs8, 6
	instrument 16
	transpose -1
	vol_env 4
	pitch_env 0
	fine_tune 210
	volume 56, 56
	note D7, 24
	note A6, 24
	note Fs7, 24
	note D7, 24
	volume 40, 40
	vol_env 8
	loop_set 0, 6
music_set11_slot02_5E3:
	note G8, 6
	note Fs8, 6
	loop 0, music_set11_slot02_5E3
	vol_env 4
	note G8, 24
	volume 56, 56
	note Cs7, 24
	note A6, 24
	note Cs7, 24
	note E7, 24
	instrument 15
	transpose -2
	fine_tune 120
	volume 40, 40
	vol_env 2
	note D7, 24
	portamento 24, A7, D8
	vol_env 1
	note D8, 24
	portamento 24, D8, D6
	loop 1, music_set11_slot02_563
	volume 24, 24
	vol_env 8
	rest 24
	note D8, 18
	note Cs8, 6
	note B7, 12
	note G7, 60
	note A7, 18
	note B7, 6
	note A7, 12
	note Fs7, 36
	volume 16, 16
	note E8, 24
	note D8, 24
	note Cs8, 24
	note B7, 24
	note A7, 12
	note B7, 12
	note Cs8, 12
	note D8, 12
	note E8, 12
	note Fs8, 12
	note G8, 12
	note A8, 36
	volume 24, 24
	note D8, 18
	note Cs8, 6
	note B7, 12
	note G7, 60
	note A7, 18
	note B7, 6
	note A7, 12
	note Fs7, 36
	volume 16, 16
	note E8, 24
	note B7, 24
	note G8, 24
	note E8, 24
	note D8, 24
	note A7, 24
	note Fs7, 24
	note D7, 24
	loop 2, music_set11_slot02_560
	instrument 16
	transpose -1
	vol_env 4
	pitch_env 0
	fine_tune 210
	volume 72, 72
	note G6, 48
	note D7, 48
	note Fs6, 48
	note D7, 48
	note E6, 36
	note D7, 12
	note Cs7, 12
	note B6, 12
	note A6, 12
	note G6, 12
	note Fs6, 24
	note G6, 24
	note Gs6, 24
	note A6, 24
	note G6, 48
	note D7, 48
	note Fs6, 36
	note D7, 12
	note Cs7, 12
	note B6, 12
	note A6, 12
	note B6, 12
	note A6, 12
	note B6, 12
	note Cs7, 12
	note D7, 12
	note E7, 12
	note Fs7, 12
	note G7, 12
	note A7, 12
	note A7, 12
	note B7, 12
	note Cs8, 12
	note D8, 12
	note E8, 12
	note Fs8, 12
	note G8, 12
	note E8, 12
	volume 80, 80
	loop_set 0, 2
music_set11_slot02_6D2:
	note D7, 72
	note D7, 6
	note E7, 6
	note Fs7, 6
	note G7, 6
	note G7, 96
	note A6, 72
	note B6, 6
	note Cs7, 6
	note D7, 6
	note E7, 6
	note Fs7, 96
	note D7, 72
	note D7, 6
	note E7, 6
	note Fs7, 6
	note G7, 6
	note G7, 96
	note A6, 24
	note E7, 24
	note G7, 24
	note E7, 24
	note D7, 96
	loop 0, music_set11_slot02_6D2
	jump music_set11_slot02_55D
music_set11_slot02_707:
	pitch_env 0
	instrument 10
	volume 120, 24
	note C8, 12
	volume 24, 120
	note C8, 12
	volume 120, 24
	note A7, 6
	volume 24, 120
	note F7, 12
	volume 120, 24
	note D7, 6
music_set11_slot02_724:
	call music_set11_slot02_9E1
	volume 120, 24
	instrument 3
	loop_set 0, 4
music_set11_slot02_72F:
	note A6, 24
	loop 0, music_set11_slot02_72F
	call music_set11_slot02_9E1
	volume 24, 120
	instrument 2
	note C7, 24
	note C7, 24
	note C7, 24
	note C7, 24
	call music_set11_slot02_9E1
	volume 120, 24
	instrument 4
	note C7, 24
	note C7, 24
	note C7, 24
	note C7, 24
	call music_set11_slot02_9E1
	volume 24, 120
	instrument 5
	loop_set 0, 4
music_set11_slot02_760:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_760
	call music_set11_slot02_9E1
	volume 120, 24
	instrument 19
	loop_set 0, 4
music_set11_slot02_777:
	note C6, 24
	loop 0, music_set11_slot02_777
	call music_set11_slot02_9E1
	instrument 18
	volume 24, 120
	note A6, 12
	volume 120, 24
	note A6, 12
	rest 24
	volume 24, 120
	note A6, 24
	volume 120, 24
	note A6, 24
	call music_set11_slot02_9E1
	volume 120, 24
	instrument 20
	note F6, 24
	note F6, 24
	note F6, 24
	note F6, 24
	call music_set11_slot02_9E1
	vol_env 8
	instrument 9
	note E7, 12
	note E7, 12
	note E7, 6
	note E7, 12
	note E7, 12
	note E7, 6
	note E7, 6
	note E7, 6
	instrument 10
	volume 120, 24
	note A7, 6
	volume 80, 64
	note A7, 6
	volume 64, 80
	note F7, 6
	volume 24, 120
	note D7, 6
	loop_set 0, 7
music_set11_slot02_7D8:
	volume 72, 72
	call music_set11_slot02_9F2
	loop 0, music_set11_slot02_7D8
	volume 72, 72
	instrument 10
	volume 120, 24
	note A7, 12
	note A7, 12
	volume 24, 120
	note F7, 6
	volume 120, 24
	note A7, 6
	note A7, 6
	note A7, 6
	volume 24, 120
	note F7, 6
	note F7, 6
	note F7, 6
	note F7, 6
	volume 56, 56
	instrument 0
	vol_env 2
	note C8, 24
	vol_env 8
	loop_set 0, 7
music_set11_slot02_815:
	call music_set11_slot02_A37
	loop 0, music_set11_slot02_815
	instrument 11
	volume 40, 40
	note C7, 24
	instrument 21
	volume 72, 72
	note E7, 24
	instrument 9
	note E7, 6
	note E7, 12
	note E7, 6
	note E7, 6
	note E7, 6
	note E7, 6
	note E7, 6
	loop_set 0, 7
music_set11_slot02_83D:
	call music_set11_slot02_A37
	loop 0, music_set11_slot02_83D
	volume 72, 72
	instrument 10
	volume 120, 24
	note C8, 12
	note C8, 12
	volume 64, 80
	note A7, 6
	volume 120, 24
	note C8, 6
	note C8, 6
	note C8, 6
	volume 64, 80
	note A7, 6
	note A7, 6
	note A7, 6
	note A7, 6
	volume 24, 120
	note F7, 6
	note F7, 6
	note D7, 6
	note D7, 6
	loop_set 0, 7
music_set11_slot02_877:
	volume 72, 72
	call music_set11_slot02_9F2
	loop 0, music_set11_slot02_877
	instrument 21
	volume 72, 72
	note E7, 12
	note E7, 12
	note E7, 6
	note E7, 12
	note E7, 6
	note E7, 12
	note E7, 12
	note E7, 12
	note E7, 12
	call music_set11_slot02_9A2
	instrument 12
	note E7, 12
	note E7, 12
	call music_set11_slot02_9A2
	instrument 12
	note E7, 6
	note E7, 6
	note E7, 6
	note E7, 6
	call music_set11_slot02_9A2
	instrument 12
	note E7, 12
	note E7, 12
	call music_set11_slot02_9A2
	instrument 9
	note E7, 6
	note E7, 6
	note E7, 6
	note E7, 6
	volume 0, 0
	vol_slide 96, 112, 0
	instrument 5
	loop_set 0, 12
music_set11_slot02_8D0:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_8D0
	vol_slide 96, 8, 8
	loop_set 0, 4
music_set11_slot02_8E3:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_8E3
	volume 0, 0
	vol_slide 96, 0, 112
	instrument 2
	loop_set 0, 12
music_set11_slot02_8FB:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_8FB
	vol_slide 96, 8, 8
	loop_set 0, 4
music_set11_slot02_90E:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_90E
	volume 0, 0
	vol_slide 96, 112, 0
	instrument 4
	loop_set 0, 12
music_set11_slot02_926:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_926
	vol_slide 96, 8, 8
	loop_set 0, 4
music_set11_slot02_939:
	note C7, 6
	note G7, 6
	note E7, 6
	note C7, 6
	loop 0, music_set11_slot02_939
	volume 0, 0
	vol_slide 96, 16, 120
	instrument 20
	loop_set 0, 8
music_set11_slot02_951:
	note C6, 6
	note G6, 6
	note E6, 6
	note C6, 6
	loop 0, music_set11_slot02_951
	vol_slide 96, 8, 8
	loop_set 0, 4
music_set11_slot02_964:
	note C6, 6
	note G6, 6
	note E6, 6
	note C6, 6
	loop 0, music_set11_slot02_964
	volume 40, 40
	instrument 14
	note E7, 12
	note E7, 12
	instrument 9
	volume 72, 72
	note E7, 6
	note E7, 12
	note E7, 6
	instrument 10
	volume 120, 24
	note A7, 6
	note A7, 6
	note A7, 6
	note A7, 6
	volume 72, 72
	note F7, 6
	note F7, 6
	volume 120, 24
	note D7, 6
	note D7, 6
	jump music_set11_slot02_724
music_set11_slot02_9A2:
	call music_set11_slot02_9CB
	note C8, 6
	note A7, 6
	note A7, 6
	note C8, 6
	volume 72, 72
	instrument 22
	note E7, 4
	note E7, 4
	note Ds7, 4
	note D7, 6
	note D7, 6
	call music_set11_slot02_9CB
	volume 56, 56
	instrument 0
	vol_env 8
	note C8, 18
	note C8, 6
	ret
music_set11_slot02_9CB:
	instrument 23
	volume 40, 40
	note A7, 6
	note F7, 6
	note F7, 6
	note A7, 6
	note F7, 6
	note F7, 6
	note A7, 6
	note F7, 6
	ret
music_set11_slot02_9E1:
	instrument 14
	volume 40, 40
	note E7, 24
	note E7, 24
	note E7, 24
	note E7, 24
	volume 72, 72
	ret
music_set11_slot02_9F2:
	instrument 13
	volume 16, 16
	note C7, 12
	volume 8, 8
	note C7, 12
	instrument 9
	volume 72, 72
	note E7, 12
	instrument 13
	volume 16, 16
	note C7, 6
	instrument 9
	volume 72, 72
	note E7, 6
	instrument 13
	volume 16, 16
	note C7, 6
	instrument 9
	volume 72, 72
	note E7, 6
	instrument 13
	volume 16, 16
	note C7, 12
	instrument 9
	volume 72, 72
	note E7, 12
	instrument 13
	volume 16, 16
	note C7, 12
	ret
music_set11_slot02_A37:
	instrument 11
	volume 40, 40
	note C7, 24
	instrument 21
	volume 72, 72
	note E7, 24
	instrument 11
	volume 40, 40
	note C7, 12
	instrument 21
	volume 72, 72
	note E7, 12
	note E7, 24
	ret
music_set11_slot02_end:
