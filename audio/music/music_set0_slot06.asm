; music_set0_slot06 (song $0A)  ROM $08:9DA3, 886 bytes. set 0 slot $06; not heard in any replay
music_set0_slot06:
	.word music_set0_slot06_end - music_set0_slot06_hdr
music_set0_slot06_hdr:
	.word music_set0_slot06_010 - music_set0_slot06_hdr	; track 0 (voice 0)
	.word music_set0_slot06_07E - music_set0_slot06_hdr	; track 1 (voice 1)
	.word music_set0_slot06_145 - music_set0_slot06_hdr	; track 2 (voice 2)
	.word music_set0_slot06_21E - music_set0_slot06_hdr	; track 3 (voice 3)
	.word music_set0_slot06_240 - music_set0_slot06_hdr	; track 4 (voice 4)
	.word music_set0_slot06_2A1 - music_set0_slot06_hdr	; track 5 (voice 5)
	.word music_set0_slot06_17D - music_set0_slot06_hdr	; track 6 (voice 6)
	.word music_set0_slot06_1FC - music_set0_slot06_hdr	; track 7 (voice 7)
music_set0_slot06_010:
	tempo 96
	player_vol 224
	instrument 1
	transpose -1
	pitch_env 0
	fine_tune 175
	vol_env 2
	volume 120, 120
	note G6, 6
	note G7, 6
	note Gs6, 6
	note Gs7, 6
	note A6, 6
	note A7, 6
	note C7, 6
	note C8, 6
	vol_env 2
	loop_set 0, 8
music_set0_slot06_036:
	note C7, 9
	note D7, 3
	rest 6
	note D7, 3
	note D7, 3
	rest 6
	note D7, 3
	note D7, 3
	note D7, 3
	note C7, 9
	loop 0, music_set0_slot06_036
	loop_set 0, 3
music_set0_slot06_051:
	vol_env 4
	note G6, 9
	note Gs6, 9
	note A6, 24
	vol_env 1
	note G6, 3
	note G6, 3
	loop 0, music_set0_slot06_051
	vol_env 4
	note G6, 9
	note Gs6, 9
	note A6, 12
	vol_env 1
	note C7, 3
	note C7, 3
	note A6, 3
	note C7, 3
	note F7, 3
	note E7, 3
	vol_env 11
	note D7, 48
	end
music_set0_slot06_07E:
	volume 56, 56
	instrument 2
	note A6, 12
	note A6, 12
	note A6, 12
	vol_env 8
	instrument 3
	call music_set0_slot06_129
	call music_set0_slot06_0FA
	call music_set0_slot06_0FA
	call music_set0_slot06_0FA
	call music_set0_slot06_108
	call music_set0_slot06_129
	call music_set0_slot06_0FA
	call music_set0_slot06_0FA
	call music_set0_slot06_0FA
	call music_set0_slot06_114
	call music_set0_slot06_138
	call music_set0_slot06_129
	call music_set0_slot06_0DC
	call music_set0_slot06_0D0
	instrument 4
	vol_env 2
	volume 96, 96
	note A6, 6
	note A6, 6
	vol_env 8
	call music_set0_slot06_0DC
	call music_set0_slot06_0D0
	call music_set0_slot06_129
	rest 48
	end
music_set0_slot06_0D0:
	rest 30
	instrument 3
	volume 56, 56
	note A6, 3
	note A6, 3
	ret
music_set0_slot06_0DC:
	call music_set0_slot06_0D0
	instrument 4
	vol_env 2
	volume 120, 72
	note A7, 3
	volume 104, 88
	note F7, 3
	volume 88, 104
	note Cs7, 3
	volume 72, 120
	note A6, 3
	vol_env 8
	ret
music_set0_slot06_0FA:
	call music_set0_slot06_108
	instrument 3
	note A6, 6
	instrument 2
	note A6, 3
	note A6, 3
	ret
music_set0_slot06_108:
	call music_set0_slot06_114
	rest 3
	note A6, 3
	note A6, 3
	note A6, 3
	ret
music_set0_slot06_114:
	instrument 2
	note A6, 3
	note A6, 3
	rest 3
	note A6, 3
	instrument 3
	note A6, 6
	instrument 2
	note A6, 3
	note A6, 3
	ret
music_set0_slot06_129:
	instrument 3
	vol_env 1
	note A6, 3
	note A6, 3
	note A6, 3
	note A6, 3
	vol_env 8
	ret
music_set0_slot06_138:
	vol_env 1
	rest 3
	note A6, 3
	note A6, 3
	note A6, 3
	vol_env 8
	ret
music_set0_slot06_145:
	rest 48
	vol_env 2
	instrument 5
	loop_set 0, 32
music_set0_slot06_14E:
	volume 88, 0
	note C7, 3
	volume 0, 48
	note C7, 3
	volume 16, 0
	note C7, 3
	volume 0, 32
	note C7, 3
	loop 0, music_set0_slot06_14E
	loop_set 0, 4
music_set0_slot06_169:
	volume 42, 42
	note C7, 9
	note C7, 9
	note C7, 24
	note C7, 3
	note C7, 3
	loop 0, music_set0_slot06_169
	rest 48
	end
music_set0_slot06_17D:
	instrument 8
	pitch_env 0
	volume 40, 120
	fine_tune 205
	vol_env 8
	transpose -5
	rest 48
	call music_set0_slot06_1A7
	call music_set0_slot06_1A7
	call music_set0_slot06_1D1
	call music_set0_slot06_1E9
	instrument 9
	pitch_env 0
	fine_tune 255
	vol_env 8
	transpose -6
	vol_env 11
	note D7, 48
	end
music_set0_slot06_1A7:
	call music_set0_slot06_1BD
	rest 18
	call music_set0_slot06_1BD
	rest 18
	call music_set0_slot06_1BD
	call music_set0_slot06_1C8
	call music_set0_slot06_1BD
	rest 18
	ret
music_set0_slot06_1BD:
	rest 12
	rest 6
	note Fs8, 3
	note Fs8, 3
	rest 6
	ret
music_set0_slot06_1C8:
	note D8, 3
	note D8, 3
	note D8, 3
	note E8, 9
	ret
music_set0_slot06_1D1:
	vol_env 9
	loop_set 0, 3
music_set0_slot06_1D6:
	rest 30
	note Cs9, 3
	note Cs9, 3
	note Cs9, 3
	note Cs9, 3
	note Cs9, 3
	note Cs9, 3
	loop 0, music_set0_slot06_1D6
	ret
music_set0_slot06_1E9:
	rest 24
	rest 3
	note A8, 3
	note G8, 3
	note F8, 3
	note G8, 3
	note F8, 3
	note E8, 3
	note C8, 3
	ret
music_set0_slot06_1FC:
	instrument 8
	pitch_env 0
	volume 40, 120
	fine_tune 205
	vol_env 8
	rest 48
	transpose -9
	call music_set0_slot06_1A7
	call music_set0_slot06_1A7
	call music_set0_slot06_1D1
	transpose -5
	call music_set0_slot06_1E9
	vol_env 11
	note Fs7, 48
	end
music_set0_slot06_21E:
	instrument 9
	pitch_env 0
	volume 8, 120
	fine_tune 255
	vol_env 8
	rest 48
	transpose -15
	call music_set0_slot06_1A7
	call music_set0_slot06_1A7
	call music_set0_slot06_1D1
	transpose -6
	call music_set0_slot06_1E9
	vol_env 11
	note A7, 48
	end
music_set0_slot06_240:
	instrument 0
	transpose -1
	vol_env 2
	pitch_env 0
	fine_tune 210
	volume 120, 120
	note G6, 12
	note Gs6, 12
	note A6, 12
	note C7, 12
	loop_set 0, 8
music_set0_slot06_258:
	volume 127, 127
	vol_slide 24, 16, 16
	portamento 24, D7, C7
	vol_slide 24, 120, 120
	portamento 12, C7, D7
	note D7, 12
	loop 0, music_set0_slot06_258
	volume 127, 127
	note G5, 24
	note A5, 24
	note C6, 24
	note E6, 24
	note G6, 12
	note A6, 12
	note C7, 12
	note E7, 12
	note G6, 6
	note A6, 6
	note C7, 6
	note E7, 6
	note G6, 3
	note A6, 3
	note C7, 3
	note E7, 3
	note G6, 3
	note A6, 3
	note C7, 3
	note E7, 3
	vol_env 11
	note D7, 48
	end
music_set0_slot06_2A1:
	vol_env 4
	transpose -18
	volume 96, 96
	transpose 0
	call music_set0_slot06_317
	transpose 4
	call music_set0_slot06_317
	transpose 8
	call music_set0_slot06_317
	transpose 12
	call music_set0_slot06_317
	volume 111, 111
	call music_set0_slot06_332
	volume 127, 127
	note Gs7, 12
	note Gs7, 12
	rest 6
	note Cs7, 6
	note C7, 12
	note Gs7, 12
	note Fs7, 12
	note Gs7, 6
	note Gs7, 6
	note C7, 12
	note Gs7, 6
	note Fs7, 6
	note C7, 12
	note Ds7, 6
	note Fs7, 6
	note Cs7, 12
	note Gs6, 12
	note Gs6, 12
	rest 6
	note Cs7, 6
	note C7, 12
	instrument 7
	call music_set0_slot06_2F5
	end
music_set0_slot06_2F5:
	loop_set 0, 3
music_set0_slot06_2F8:
	rest 12
	note A6, 12
	rest 6
	note A6, 6
	note A6, 12
	loop 0, music_set0_slot06_2F8
	rest 12
	note A6, 12
	rest 6
	note A6, 6
	note A6, 3
	note A6, 3
	note A6, 3
	note A6, 3
	ret
music_set0_slot06_317:
	instrument 11
	note Gs5, 1
	note D5, 1
	note F5, 1
	note B5, 1
	note F5, 1
	note C5, 1
	note F5, 1
	note B5, 1
	note F5, 1
	note Gs5, 1
	note D5, 1
	note F5, 1
	ret
music_set0_slot06_332:
	instrument 10
	transpose -10
	loop_set 0, 2
music_set0_slot06_339:
	note Gs7, 1
	note D7, 1
	note F7, 1
	note B7, 1
	note F7, 1
	note C7, 1
	note F7, 1
	note B7, 1
	note F7, 1
	rest 3
	rest 9
	note A7, 1
	note C7, 1
	note F7, 1
	rest 9
	note F7, 1
	note Gs7, 1
	note F7, 1
	rest 3
	note Gs7, 1
	note D7, 1
	note F7, 1
	rest 3
	note F7, 1
	note F7, 1
	note F7, 1
	rest 48
	loop 0, music_set0_slot06_339
	transpose 0
	ret
music_set0_slot06_end:
