; music_set11_slot06 (song $31)  ROM $08:B3D4, 507 bytes. set 11 slot $06; not heard
music_set11_slot06:
	.word music_set11_slot06_end - music_set11_slot06_hdr
music_set11_slot06_hdr:
	.word music_set11_slot06_010 - music_set11_slot06_hdr	; track 0 (voice 0)
	.word music_set11_slot06_05D - music_set11_slot06_hdr	; track 1 (voice 1)
	.word music_set11_slot06_0CB - music_set11_slot06_hdr	; track 2 (voice 2)
	.word music_set11_slot06_12A - music_set11_slot06_hdr	; track 3 (voice 3)
	.word music_set11_slot06_143 - music_set11_slot06_hdr	; track 4 (voice 4)
	.word music_set11_slot06_15C - music_set11_slot06_hdr	; track 5 (voice 5)
	.word music_set11_slot06_177 - music_set11_slot06_hdr	; track 6 (voice 6)
	.word music_set11_slot06_192 - music_set11_slot06_hdr	; track 7 (voice 7)
music_set11_slot06_010:
	tempo 106
	player_vol 144
	instrument 26
	pitch_env 0
	fine_tune 215
	transpose 2
	vol_env 4
	volume 0, 0
	vol_slide 48, 127, 127
	loop_set 0, 12
music_set11_slot06_028:
	note C6, 6
	note C6, 6
	rest 12
	note D6, 12
	note Ds6, 12
	loop 0, music_set11_slot06_028
	player_vol 112
	note C7, 12
	note G6, 12
	note D7, 12
	note A6, 12
	note E7, 12
	note D7, 12
	note C7, 8
	note D7, 4
	tempo 98
	note C7, 12
	tempo 93
	note F7, 24
	note D7, 24
	tempo 88
	note C7, 12
	note G6, 12
	note E6, 12
	note C6, 12
	end
music_set11_slot06_05D:
	transpose -5
	call music_set11_slot06_076
	transpose 7
	call music_set11_slot06_0AE
	vol_env 11
	note A7, 24
	note B7, 24
	vol_env 2
	vol_slide 48, 0, 16
	note C8, 48
	end
music_set11_slot06_076:
	instrument 8
	vol_env 2
	pitch_env 2
	fine_tune 205
	volume 15, 15
	rest 96
	rest 96
	loop_set 1, 4
music_set11_slot06_088:
	vol_slide 48, 8, 120
	loop_set 0, 8
music_set11_slot06_08F:
	note G8, 3
	note Gs8, 3
	loop 0, music_set11_slot06_08F
	vol_slide 48, 31, 0
	loop_set 0, 8
music_set11_slot06_09E:
	note G8, 3
	note Gs8, 3
	loop 0, music_set11_slot06_09E
	loop 1, music_set11_slot06_088
	volume 96, 96
	ret
music_set11_slot06_0AE:
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 12
	note D7, 4
	note D7, 4
	note D7, 4
	note D7, 12
	note E7, 12
	note F7, 12
	note G7, 12
	note E7, 4
	note F7, 4
	note G7, 4
	ret
music_set11_slot06_0CB:
	transpose 2
	call music_set11_slot06_0E2
	call music_set11_slot06_107
	vol_env 11
	note A8, 24
	note B8, 24
	vol_env 2
	vol_slide 48, 16, 0
	note C9, 48
	end
music_set11_slot06_0E2:
	instrument 26
	pitch_env 2
	fine_tune 215
	vol_env 2
	loop_set 0, 6
music_set11_slot06_0ED:
	volume 32, 0
	vol_slide 48, 120, 29
	note C7, 48
	volume 0, 32
	vol_slide 48, 88, 120
	note B6, 48
	loop 0, music_set11_slot06_0ED
	volume 120, 8
	ret
music_set11_slot06_107:
	vol_env 4
	note C8, 12
	note G7, 4
	note C8, 4
	note E8, 4
	note D8, 12
	note D8, 4
	note E8, 4
	note F8, 4
	note E8, 8
	note C8, 4
	note D8, 8
	note B7, 4
	note C8, 12
	note E8, 4
	note F8, 4
	note G8, 4
	ret
music_set11_slot06_12A:
	transpose 5
	call music_set11_slot06_0E2
	transpose -3
	call music_set11_slot06_107
	vol_env 11
	note F8, 24
	note G8, 24
	vol_env 2
	vol_slide 48, 8, 8
	note G8, 48
	end
music_set11_slot06_143:
	transpose 10
	call music_set11_slot06_0E2
	transpose -10
	call music_set11_slot06_107
	vol_env 11
	note C8, 24
	note D8, 24
	vol_env 2
	vol_slide 48, 0, 16
	note E8, 48
	end
music_set11_slot06_15C:
	transpose 2
	call music_set11_slot06_076
	transpose 2
	call music_set11_slot06_0AE
	transpose 7
	vol_env 11
	note F7, 24
	note G7, 24
	vol_env 2
	vol_slide 48, 8, 8
	note G7, 48
	end
music_set11_slot06_177:
	transpose 7
	call music_set11_slot06_076
	transpose -5
	call music_set11_slot06_0AE
	transpose 7
	vol_env 11
	note C7, 24
	note D7, 24
	vol_env 2
	vol_slide 48, 16, 0
	note E7, 48
	end
music_set11_slot06_192:
	vol_env 4
	loop_set 0, 11
music_set11_slot06_197:
	volume 127, 127
	instrument 14
	note E7, 6
	note E7, 6
	instrument 28
	volume 111, 111
	note C7, 12
	instrument 14
	volume 127, 127
	note E7, 6
	note E7, 3
	note E7, 3
	instrument 28
	volume 111, 111
	note C7, 6
	instrument 10
	volume 127, 127
	note F6, 6
	loop 0, music_set11_slot06_197
	instrument 28
	note A6, 12
	note A6, 12
	instrument 10
	note F7, 3
	note F7, 6
	note F7, 3
	note C6, 6
	note C6, 6
	instrument 16
	transpose -1
	vol_env 4
	pitch_env 0
	fine_tune 210
	volume 127, 127
	loop_set 0, 8
music_set11_slot06_1E6:
	note C6, 12
	loop 0, music_set11_slot06_1E6
	vol_env 11
	note C8, 24
	note C8, 24
	vol_env 2
	vol_slide 48, 8, 8
	note C8, 48
	end
music_set11_slot06_end:
