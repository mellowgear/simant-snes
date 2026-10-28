; music_caste_control (song $06)  ROM $08:A741, 551 bytes. slot $0E: Caste Control panel
music_caste_control:
	.word music_caste_control_end - music_caste_control_hdr
music_caste_control_hdr:
	.word music_caste_control_010 - music_caste_control_hdr	; track 0 (voice 0)
	.word music_caste_control_07D - music_caste_control_hdr	; track 1 (voice 1)
	.word music_caste_control_0B7 - music_caste_control_hdr	; track 2 (voice 2)
	.word music_caste_control_0FE - music_caste_control_hdr	; track 3 (voice 3)
	.word music_caste_control_157 - music_caste_control_hdr	; track 4 (voice 4)
	.word music_caste_control_1C2 - music_caste_control_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_caste_control_010:
	tempo 83
	player_vol 176
	instrument 14
	pitch_env 0
	volume 72, 120
	fine_tune 125
	vol_env 8
	transpose -2
music_caste_control_021:
	loop_set 1, 2
music_caste_control_024:
	loop_set 0, 2
music_caste_control_027:
	note C8, 6
	note E8, 6
	note Fs8, 6
	note G8, 6
	note C7, 6
	note E7, 6
	note Fs7, 6
	note G7, 6
	loop 0, music_caste_control_027
	loop_set 0, 2
music_caste_control_03E:
	note G7, 6
	note B7, 6
	note C8, 6
	note D8, 6
	note G6, 6
	note B6, 6
	note C7, 6
	note D7, 6
	loop 0, music_caste_control_03E
	loop 1, music_caste_control_024
	call music_caste_control_05C
	jump music_caste_control_021
music_caste_control_05C:
	rest 6
	note C8, 6
	note B7, 6
	note A7, 6
	note B7, 6
	note C8, 6
	note Cs8, 6
	note Cs8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	note D8, 6
	ret
music_caste_control_07D:
	instrument 14
	pitch_env 0
	volume 96, 96
	fine_tune 125
	vol_env 8
music_caste_control_088:
	transpose 22
	loop_set 1, 2
music_caste_control_08D:
	loop_set 0, 4
music_caste_control_090:
	note E5, 6
	note C5, 6
	note G5, 6
	note C5, 6
	loop 0, music_caste_control_090
	loop_set 0, 4
music_caste_control_09F:
	note B5, 6
	note G5, 6
	note D6, 6
	note G5, 6
	loop 0, music_caste_control_09F
	loop 1, music_caste_control_08D
	transpose -7
	call music_caste_control_05C
	jump music_caste_control_088
music_caste_control_0B7:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 12
	fine_tune 210
	volume 96, 96
music_caste_control_0C4:
	call music_caste_control_0CA
	jump music_caste_control_0C4
music_caste_control_0CA:
	loop_set 1, 2
music_caste_control_0CD:
	loop_set 0, 8
music_caste_control_0D0:
	note C5, 6
	note C6, 6
	loop 0, music_caste_control_0D0
	loop_set 0, 8
music_caste_control_0DB:
	note G4, 6
	note G5, 6
	loop 0, music_caste_control_0DB
	loop 1, music_caste_control_0CD
	loop_set 0, 4
music_caste_control_0EA:
	note C5, 6
	note C6, 6
	loop 0, music_caste_control_0EA
	loop_set 0, 4
music_caste_control_0F5:
	note D5, 6
	note D6, 6
	loop 0, music_caste_control_0F5
	ret
music_caste_control_0FE:
	instrument 14
	transpose -2
	vol_env 1
	pitch_env 0
	volume 104, 104
	fine_tune 125
music_caste_control_10B:
	loop_set 1, 2
music_caste_control_10E:
	loop_set 0, 2
music_caste_control_111:
	rest 6
	note C7, 6
	note C7, 9
	note B6, 3
	note C7, 3
	note B6, 3
	note C7, 18
	loop 0, music_caste_control_111
	loop_set 0, 2
music_caste_control_126:
	rest 6
	note G6, 6
	note G6, 9
	note Fs6, 3
	note G6, 3
	note Fs6, 3
	note G6, 18
	loop 0, music_caste_control_126
	loop 1, music_caste_control_10E
	note C7, 12
	note E7, 9
	note C7, 3
	note C7, 12
	note E7, 6
	note C7, 6
	note D7, 12
	note Fs7, 9
	note D7, 3
	note D7, 12
	note Fs7, 6
	note D7, 6
	jump music_caste_control_10B
music_caste_control_157:
	vol_env 8
	pitch_env 0
	transpose 2
	fine_tune 210
music_caste_control_15F:
	loop_set 0, 8
music_caste_control_162:
	volume 120, 8
	instrument 13
	note C7, 6
	note C7, 6
	volume 72, 120
	instrument 15
	note C7, 6
	instrument 6
	note F7, 6
	instrument 18
	volume 32, 32
	note D7, 6
	volume 16, 16
	note D7, 6
	instrument 5
	volume 96, 96
	note C7, 6
	note C7, 6
	loop 0, music_caste_control_162
	loop_set 0, 3
music_caste_control_192:
	instrument 18
	volume 32, 32
	note D7, 6
	volume 16, 16
	note D7, 6
	instrument 5
	volume 96, 96
	note C7, 6
	instrument 18
	volume 32, 32
	note D7, 6
	loop 0, music_caste_control_192
	instrument 5
	volume 96, 96
	note C7, 3
	note C7, 6
	note C7, 3
	note C7, 6
	note C7, 6
	jump music_caste_control_15F
music_caste_control_1C2:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 0
	fine_tune 210
	volume 120, 40
music_caste_control_1CF:
	loop_set 1, 2
music_caste_control_1D2:
	loop_set 0, 2
music_caste_control_1D5:
	note G7, 6
	note C8, 6
	note E7, 6
	note D8, 6
	note G7, 6
	note E7, 6
	note G8, 6
	note C8, 6
	loop 0, music_caste_control_1D5
	loop_set 0, 2
music_caste_control_1EC:
	note D7, 6
	note B7, 6
	note G7, 6
	note D8, 6
	note G7, 6
	note D7, 6
	note G8, 6
	note D8, 6
	loop 0, music_caste_control_1EC
	loop 1, music_caste_control_1D2
	note C7, 6
	note E7, 6
	note G7, 6
	note C8, 6
	note E8, 6
	note G8, 6
	note C9, 6
	note E9, 6
	note D7, 6
	note Fs7, 6
	note A7, 6
	note D8, 6
	note E8, 6
	note Fs8, 6
	note E8, 6
	note D8, 6
	jump music_caste_control_1CF
music_caste_control_end:
