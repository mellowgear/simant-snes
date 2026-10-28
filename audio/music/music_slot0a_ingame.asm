; music_slot0a_ingame (song $04)  ROM $08:A653, 236 bytes. slot $0A in game sets (set 0 uses slot $0A for the Ant Information music); not heard
music_slot0a_ingame:
	.word music_slot0a_ingame_end - music_slot0a_ingame_hdr
music_slot0a_ingame_hdr:
	.word music_slot0a_ingame_010 - music_slot0a_ingame_hdr	; track 0 (voice 0)
	.word music_slot0a_ingame_032 - music_slot0a_ingame_hdr	; track 1 (voice 1)
	.word music_slot0a_ingame_053 - music_slot0a_ingame_hdr	; track 2 (voice 2)
	.word music_slot0a_ingame_09D - music_slot0a_ingame_hdr	; track 3 (voice 3)
	.word music_slot0a_ingame_0CA - music_slot0a_ingame_hdr	; track 4 (voice 4)
	.word music_slot0a_ingame_0DB - music_slot0a_ingame_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_slot0a_ingame_010:
	tempo 63
	player_vol 176
	instrument 17
	transpose 11
	vol_env 2
	pitch_env 0
	volume 120, 120
	fine_tune 175
	note D6, 12
	note A5, 12
	note B5, 12
	note Fs5, 12
	note G5, 12
	note A5, 12
	note D6, 12
	note D5, 12
	end
music_slot0a_ingame_032:
	instrument 18
	vol_env 2
	transpose 12
	loop_set 0, 7
music_slot0a_ingame_03B:
	volume 26, 26
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	loop 0, music_slot0a_ingame_03B
	volume 26, 26
	note C7, 12
	end
music_slot0a_ingame_053:
	instrument 7
	transpose 2
	pitch_env 0
	volume 64, 64
	fine_tune 215
	vol_env 1
	call music_slot0a_ingame_064
	end
music_slot0a_ingame_064:
	note D7, 6
	note Fs7, 3
	note E7, 3
	note Fs7, 3
	note E7, 3
	note D7, 3
	note Cs7, 3
	note B6, 6
	note D7, 3
	note Cs7, 3
	note D7, 3
	note Cs7, 3
	note B6, 3
	note A6, 3
	note G6, 3
	note A6, 3
	note B6, 3
	note D7, 3
	note A6, 3
	note B6, 3
	note Cs7, 3
	note E7, 3
	note D7, 3
	note Fs7, 3
	note A7, 3
	note Cs8, 3
	note D8, 6
	note D7, 6
	ret
music_slot0a_ingame_09D:
	transpose 0
	pitch_env 0
	fine_tune 175
	volume 80, 80
	loop_set 0, 3
music_slot0a_ingame_0A9:
	vol_env 4
	instrument 13
	rest 6
	note D7, 6
	vol_env 1
	instrument 5
	note C7, 6
	instrument 13
	note C7, 3
	note F7, 3
	loop 0, music_slot0a_ingame_0A9
	vol_env 9
	note D6, 12
	note D6, 6
	note D6, 6
	end
music_slot0a_ingame_0CA:
	instrument 7
	transpose -3
	pitch_env 0
	volume 56, 56
	fine_tune 215
	vol_env 1
	call music_slot0a_ingame_064
	end
music_slot0a_ingame_0DB:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 0
	fine_tune 210
	volume 80, 80
	call music_slot0a_ingame_064
	end
music_slot0a_ingame_end:
