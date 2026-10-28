; music_set11_slot04 (song $17)  ROM $08:DE1B, 264 bytes. set 11 slot $04; not heard
music_set11_slot04:
	.word music_set11_slot04_end - music_set11_slot04_hdr
music_set11_slot04_hdr:
	.word music_set11_slot04_010 - music_set11_slot04_hdr	; track 0 (voice 0)
	.word music_set11_slot04_030 - music_set11_slot04_hdr	; track 1 (voice 1)
	.word music_set11_slot04_066 - music_set11_slot04_hdr	; track 2 (voice 2)
	.word music_set11_slot04_06E - music_set11_slot04_hdr	; track 3 (voice 3)
	.word music_set11_slot04_076 - music_set11_slot04_hdr	; track 4 (voice 4)
	.word music_set11_slot04_0A9 - music_set11_slot04_hdr	; track 5 (voice 5)
	.word music_set11_slot04_0C6 - music_set11_slot04_hdr	; track 6 (voice 6)
	.word music_set11_slot04_0E3 - music_set11_slot04_hdr	; track 7 (voice 7)
music_set11_slot04_010:
	tempo 58
	player_vol 144
	instrument 13
	vol_env 1
	loop_set 1, 5
music_set11_slot04_01B:
	volume 32, 32
	vol_slide 48, 4, 4
	loop_set 0, 12
music_set11_slot04_025:
	note C8, 4
	loop 0, music_set11_slot04_025
	loop 1, music_set11_slot04_01B
	end
music_set11_slot04_030:
	transpose 0
	call music_set11_slot04_036
	end
music_set11_slot04_036:
	volume 103, 103
	instrument 27
	vol_env 2
	pitch_env 0
	fine_tune 210
	loop_set 0, 4
music_set11_slot04_044:
	note C8, 6
	note C7, 6
	note A7, 6
	note F7, 6
	note G7, 6
	note E7, 6
	note F7, 6
	note D7, 6
	loop 0, music_set11_slot04_044
	vol_slide 48, 0, 0
	loop_set 0, 8
music_set11_slot04_05F:
	note C9, 6
	loop 0, music_set11_slot04_05F
	ret
music_set11_slot04_066:
	transpose -5
	rest 2
	call music_set11_slot04_036
	end
music_set11_slot04_06E:
	transpose -12
	rest 4
	call music_set11_slot04_036
	end
music_set11_slot04_076:
	call music_set11_slot04_09B
	call music_set11_slot04_093
	note C8, 48
	call music_set11_slot04_093
	note D8, 48
	call music_set11_slot04_093
	note C8, 48
	call music_set11_slot04_093
	note B7, 48
	call music_set11_slot04_093
	note C7, 48
	end
music_set11_slot04_093:
	volume 32, 32
	vol_slide 48, 72, 72
	ret
music_set11_slot04_09B:
	instrument 26
	transpose 2
	vol_env 2
	pitch_env 2
	volume 64, 64
	fine_tune 215
	ret
music_set11_slot04_0A9:
	call music_set11_slot04_09B
	call music_set11_slot04_093
	note E8, 48
	call music_set11_slot04_093
	note B7, 48
	call music_set11_slot04_093
	note A7, 48
	call music_set11_slot04_093
	note G7, 48
	call music_set11_slot04_093
	note G7, 48
	end
music_set11_slot04_0C6:
	call music_set11_slot04_09B
	call music_set11_slot04_093
	note G7, 48
	call music_set11_slot04_093
	note F7, 48
	call music_set11_slot04_093
	note E7, 48
	call music_set11_slot04_093
	note D7, 48
	call music_set11_slot04_093
	note C8, 48
	end
music_set11_slot04_0E3:
	instrument 16
	transpose -1
	vol_env 2
	pitch_env 2
	fine_tune 210
	note E7, 36
	note F7, 6
	note G7, 6
	note D7, 36
	note E7, 6
	note F7, 6
	note C7, 36
	note D7, 6
	note E7, 6
	note B6, 36
	note C7, 6
	note D7, 6
	note C7, 48
	end
music_set11_slot04_end:
