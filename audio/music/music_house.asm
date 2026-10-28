; music_house (song $16)  ROM $08:AB33, 977 bytes. slot $18 of sets 9/10: inside the house (full game)
music_house:
	.word music_house_end - music_house_hdr
music_house_hdr:
	.word music_house_010 - music_house_hdr	; track 0 (voice 0)
	.word music_house_0E7 - music_house_hdr	; track 1 (voice 1)
	.word music_house_207 - music_house_hdr	; track 2 (voice 2)
	.word music_house_361 - music_house_hdr	; track 3 (voice 3)
	.word music_house_2A7 - music_house_hdr	; track 4 (voice 4)
	.word music_house_1B5 - music_house_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_house_010:
	tempo 100
	player_vol 144
	instrument 14
	pitch_env 0
	volume 120, 120
	fine_tune 125
	vol_env 4
	transpose -2
music_house_021:
	note A6, 3
	note B6, 9
	note Cs7, 3
	call music_house_0A0
	note A6, 3
	note B6, 9
	note Cs7, 3
	call music_house_0A0
	note D7, 3
	note E7, 9
	note Fs7, 3
	loop_set 0, 2
music_house_03C:
	vol_env 8
	note G7, 4
	note G7, 4
	note G7, 4
	vol_env 4
	note G7, 12
	loop 0, music_house_03C
	loop_set 0, 2
music_house_04F:
	vol_env 8
	note D7, 4
	note D7, 4
	note D7, 4
	vol_env 4
	note D7, 12
	loop 0, music_house_04F
	vol_env 8
	note G7, 4
	note G7, 4
	note G7, 4
	vol_env 4
	note G7, 12
	vol_env 8
	note G7, 4
	note G7, 4
	note G7, 4
	note G7, 4
	note Fs7, 4
	note G7, 4
	loop_set 0, 6
music_house_07C:
	note A7, 4
	loop 0, music_house_07C
	note A7, 9
	jump music_house_021
music_house_087:
	vol_env 4
	note D7, 33
	vol_env 8
	note A7, 3
	note Fs7, 9
	note D7, 3
	vol_env 4
	note B6, 33
	vol_env 8
	note A7, 3
	note Fs7, 9
	note B6, 3
	ret
music_house_0A0:
	call music_house_087
	vol_env 4
	note G6, 33
	vol_env 8
	note G6, 3
	note B6, 9
	note Cs7, 3
	vol_env 4
	note A6, 4
	note A6, 4
	note A6, 4
	note Cs7, 4
	note Cs7, 4
	note Cs7, 4
	note D7, 4
	note D7, 4
	note D7, 4
	note E7, 4
	note E7, 4
	note E7, 4
	call music_house_087
	note G6, 9
	note G6, 3
	note B6, 9
	note D7, 3
	note A6, 9
	note A6, 3
	note Cs7, 9
	note E7, 3
	vol_env 4
	note D7, 12
	note Fs7, 12
	vol_env 8
	note D7, 9
	ret
music_house_0E7:
	instrument 14
	pitch_env 0
	volume 120, 72
	fine_tune 125
	vol_env 8
	transpose -2
	rest 15
	rest 9
music_house_0F8:
	call music_house_14E
	note D9, 33
	call music_house_14E
	note D9, 24
	call music_house_139
	note Fs8, 4
	note G8, 4
	note Gs8, 4
	note A8, 12
	note Fs8, 4
	note G8, 4
	note Gs8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	call music_house_139
	note E9, 4
	note Cs9, 4
	note B8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	note G8, 4
	note Fs8, 4
	note E8, 4
	note D8, 4
	note Cs8, 4
	note A7, 4
	note D7, 9
	jump music_house_0F8
music_house_139:
	note G8, 4
	note A8, 4
	note B8, 4
	note D9, 12
	note G8, 4
	note A8, 4
	note B8, 4
	note D9, 4
	note E9, 4
	note D9, 4
	ret
music_house_14E:
	note Fs8, 3
	note D8, 9
	note A7, 3
	note Fs8, 33
	note Fs8, 3
	note D8, 9
	note B7, 3
	note Fs8, 33
	note G8, 3
	note D8, 9
	note B7, 3
	note G8, 24
	note A8, 4
	note E8, 4
	note Cs8, 4
	note A7, 4
	note Cs8, 4
	note E8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	note G8, 4
	note Fs8, 4
	note E8, 4
	note D8, 9
	note Fs8, 3
	note D8, 9
	note A7, 3
	note Fs8, 33
	note Fs8, 3
	note D8, 9
	note B7, 3
	note Fs8, 24
	note G8, 4
	note D8, 4
	note B7, 4
	note G7, 4
	note B7, 4
	note D8, 4
	note A8, 4
	note E8, 4
	note Cs8, 4
	note A7, 4
	note Cs8, 4
	note E8, 4
	note D9, 4
	note A8, 4
	note Fs8, 4
	note D8, 4
	note Fs8, 4
	note A8, 4
	ret
music_house_1B5:
	instrument 14
	pitch_env 0
	volume 72, 120
	fine_tune 125
	vol_env 8
	transpose -7
	rest 15
	rest 9
music_house_1C6:
	call music_house_14E
	note D9, 33
	call music_house_14E
	note D9, 24
	call music_house_139
	note Fs8, 4
	note G8, 4
	note Gs8, 4
	note A8, 12
	note Fs8, 4
	note G8, 4
	note Gs8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	call music_house_139
	note E9, 4
	note Cs9, 4
	note B8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	note G8, 4
	note Fs8, 4
	note E8, 4
	note D8, 4
	note Cs8, 4
	note A7, 4
	note D7, 9
	jump music_house_1C6
music_house_207:
	transpose 0
	pitch_env 0
	fine_tune 0
	vol_env 1
	rest 15
music_house_211:
	loop_set 1, 2
music_house_214:
	loop_set 0, 6
music_house_217:
	call music_house_289
	loop 0, music_house_217
	instrument 5
	volume 104, 56
	note A6, 8
	note A6, 8
	note A6, 4
	note A6, 4
	instrument 6
	volume 56, 104
	note C7, 8
	note A6, 8
	instrument 5
	volume 104, 56
	note A6, 4
	note A6, 4
	loop_set 0, 7
music_house_240:
	call music_house_289
	loop 0, music_house_240
	instrument 6
	volume 56, 104
	note A7, 9
	note C7, 3
	note A6, 9
	note F6, 3
	loop 1, music_house_214
	loop_set 0, 6
music_house_25B:
	instrument 6
	volume 40, 120
	note C7, 12
	note C7, 9
	instrument 18
	volume 64, 0
	note C7, 3
	loop 0, music_house_25B
	vol_slide 36, 120, 120
	instrument 6
	loop_set 0, 4
music_house_278:
	note F6, 8
	loop 0, music_house_278
	note A7, 4
	note C7, 4
	note A6, 4
	note F6, 4
	jump music_house_211
music_house_289:
	instrument 18
	volume 16, 48
	note C7, 9
	volume 8, 24
	note C7, 3
	volume 104, 56
	instrument 5
	note A6, 9
	volume 16, 48
	instrument 18
	note C7, 3
	volume 96, 96
	ret
music_house_2A7:
	instrument 28
	vol_env 2
	pitch_env 0
	fine_tune 120
	rest 15
music_house_2B1:
	call music_house_2B7
	jump music_house_2B1
music_house_2B7:
	loop_set 0, 2
music_house_2BA:
	transpose -2
	volume 104, 104
	call music_house_33E
	note G7, 1
	note B7, 1
	note D8, 1
	note G8, 9
	note Fs8, 3
	note E8, 9
	note D8, 3
	note Cs8, 9
	note B7, 3
	vol_env 8
	note E8, 24
	note A7, 24
	call music_house_33E
	note G7, 1
	note B7, 1
	note D8, 1
	note E8, 9
	note D8, 3
	note Cs8, 9
	note B7, 3
	note E8, 9
	note A7, 3
	note D8, 4
	note E8, 4
	note Fs8, 4
	note G8, 4
	note Fs8, 4
	note E8, 4
	vol_env 8
	note D8, 9
	note A6, 3
	note B6, 9
	note Cs7, 3
	loop 0, music_house_2BA
	vol_env 1
	transpose 10
	note G7, 9
	note B7, 3
	note Cs8, 9
	vol_env 4
	note D8, 27
	vol_env 1
	note D7, 9
	note Fs7, 3
	note G7, 9
	vol_env 4
	note A7, 27
	vol_env 1
	note G7, 9
	note B7, 3
	note Cs8, 9
	vol_env 4
	note D8, 27
	vol_env 8
	note E8, 12
	note Cs8, 12
	note B7, 9
	note D8, 3
	note B7, 9
	note A7, 3
	ret
music_house_33E:
	rest 9
	vol_env 1
	note D7, 1
	note Fs7, 1
	note A7, 1
	note D8, 9
	note E8, 3
	note Fs8, 12
	note A8, 12
	note D8, 9
	note Cs8, 3
	note B7, 9
	note A7, 3
	note A7, 12
	note B7, 12
	vol_env 1
	rest 9
	ret
music_house_361:
	instrument 14
	pitch_env 0
	volume 120, 120
	fine_tune 125
	vol_env 4
	transpose -2
	rest 15
music_house_370:
	loop_set 1, 2
music_house_373:
	call music_house_3B5
	loop_set 0, 2
	note A5, 24
	loop 0, music_house_3B8
	call music_house_3B5
	note G5, 24
	note A5, 24
	note D6, 24
	note D6, 24
	loop 1, music_house_373
	loop_set 0, 4
	note G5, 24
	loop 0, music_house_3B8
	loop_set 0, 4
	note D6, 24
	loop 0, music_house_3B8
	loop_set 0, 4
	note G5, 24
	loop 0, music_house_3B8
	loop_set 0, 4
	note A5, 24
	loop 0, music_house_3B8
	jump music_house_370
music_house_3B5:
	loop_set 0, 2
music_house_3B8:
	note D6, 24
	loop 0, music_house_3B8
	loop_set 0, 2
	note B5, 24
	loop 0, music_house_3B8
	loop_set 0, 2
	note G5, 24
	loop 0, music_house_3B8
	ret
music_house_end:
