; music_ant_information (song $09)  ROM $08:C360, 955 bytes. set 0 slot $0A: Ant Information (encyclopedia)
music_ant_information:
	.word music_ant_information_end - music_ant_information_hdr
music_ant_information_hdr:
	.word music_ant_information_010 - music_ant_information_hdr	; track 0 (voice 0)
	.word music_ant_information_092 - music_ant_information_hdr	; track 1 (voice 1)
	.word music_ant_information_133 - music_ant_information_hdr	; track 2 (voice 2)
	.word music_ant_information_1BC - music_ant_information_hdr	; track 3 (voice 3)
	.word music_ant_information_247 - music_ant_information_hdr	; track 4 (voice 4)
	.word music_ant_information_262 - music_ant_information_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_ant_information_323 - music_ant_information_hdr	; track 7 (voice 7)
music_ant_information_010:
	tempo 100
	player_vol 144
	instrument 1
	transpose 11
	vol_env 4
	pitch_env 0
	volume 104, 104
	fine_tune 175
	rest 12
music_ant_information_023:
	call music_ant_information_06E
	call music_ant_information_06E
	call music_ant_information_077
	call music_ant_information_077
	call music_ant_information_080
	call music_ant_information_080
	call music_ant_information_06E
	call music_ant_information_06E
	loop_set 0, 2
music_ant_information_03E:
	call music_ant_information_06E
	call music_ant_information_077
	call music_ant_information_080
	call music_ant_information_06E
	call music_ant_information_077
	call music_ant_information_06E
	call music_ant_information_089
	note G6, 12
	note G5, 12
	note C6, 12
	note C6, 12
	note A5, 12
	note A5, 12
	note D6, 12
	note E6, 12
	note C6, 12
	note C6, 12
	loop 0, music_ant_information_03E
	jump music_ant_information_023
music_ant_information_06E:
	note C6, 8
	note C6, 4
	note E6, 8
	note G6, 4
	ret
music_ant_information_077:
	note F6, 8
	note F6, 4
	note A6, 8
	note C7, 4
	ret
music_ant_information_080:
	note G5, 8
	note G5, 4
	note B5, 8
	note D6, 4
	ret
music_ant_information_089:
	note D6, 8
	note D6, 4
	note E6, 8
	note F6, 4
	ret
music_ant_information_092:
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -12
	fine_tune 210
	volume 127, 127
music_ant_information_09F:
	call music_ant_information_0AF
	call music_ant_information_0DA
	vol_env 1
	note C8, 12
	call music_ant_information_0DA
	jump music_ant_information_09F
music_ant_information_0AF:
	vol_env 4
	note G7, 4
	note A7, 4
	note B7, 4
	note C8, 12
	note G7, 12
	note E7, 12
	note C7, 12
	note A7, 12
	note F8, 4
	note E8, 4
	note D8, 4
	note C8, 12
	note G7, 12
	note F7, 12
	note E7, 12
	note D7, 12
	note B6, 12
	note C7, 12
	note E7, 12
	note C7, 24
	ret
music_ant_information_0DA:
	note G7, 12
	note C8, 8
	note G7, 4
	note F7, 4
	note G7, 4
	note A7, 4
	note C8, 8
	note D8, 4
	note F8, 12
	note E8, 12
	vol_env 8
	note C8, 24
	vol_env 4
	note F8, 4
	note E8, 4
	note D8, 4
	note C8, 8
	note B7, 4
	note F7, 8
	note A7, 4
	note C8, 8
	note E7, 4
	note D7, 4
	note E7, 4
	note F7, 4
	note G7, 4
	note A7, 4
	note E8, 4
	vol_env 1
	note D8, 24
	vol_env 4
	note E7, 8
	note G7, 4
	note C8, 8
	note E7, 4
	note D8, 12
	vol_env 8
	note A7, 12
	vol_env 4
	note F8, 8
	note E8, 4
	note D8, 8
	note B7, 4
	note C7, 12
	ret
music_ant_information_133:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 10
	volume 111, 79
	vol_env 1
	rest 12
music_ant_information_142:
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	rest 8
	note A7, 4
	rest 8
	note A7, 4
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	vol_env 4
	note F7, 12
	note E7, 12
	note D7, 12
	note B6, 12
	note C7, 12
	note E7, 12
	note C7, 24
	loop_set 0, 2
music_ant_information_175:
	vol_env 1
	note C8, 4
	note C8, 4
	note C8, 4
	note C8, 8
	note C8, 4
	note F7, 4
	note F7, 4
	note F7, 4
	note F7, 8
	note F7, 4
	note B7, 8
	note B7, 4
	note B7, 8
	note B7, 4
	note G7, 12
	note G7, 12
	vol_env 8
	note F7, 12
	note D7, 12
	note C8, 12
	note B7, 12
	note A7, 12
	note B7, 12
	note A7, 24
	vol_env 4
	note G7, 24
	note A7, 24
	note C8, 20
	note D8, 4
	vol_env 1
	note C8, 24
	loop 0, music_ant_information_175
	jump music_ant_information_142
music_ant_information_1BC:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 10
	volume 79, 111
	vol_env 1
	vol_env 4
	rest 12
music_ant_information_1CD:
	rest 8
	note G7, 4
	rest 8
	note G7, 4
	rest 8
	note G7, 4
	rest 8
	note G7, 4
	rest 8
	note D7, 4
	rest 8
	note D7, 4
	rest 8
	note G7, 4
	rest 8
	note G7, 4
	vol_env 4
	note A7, 12
	note C8, 12
	note G7, 12
	note D7, 12
	note E7, 12
	note G7, 12
	note C8, 24
	loop_set 0, 2
music_ant_information_200:
	vol_env 1
	note G7, 4
	note G7, 4
	note G7, 4
	note G7, 8
	note G7, 4
	note A7, 4
	note A7, 4
	note A7, 4
	note A7, 8
	note A7, 4
	note G7, 8
	note G7, 4
	note G7, 8
	note G7, 4
	note D7, 12
	note D7, 12
	vol_env 8
	note A7, 12
	note G7, 12
	note F7, 12
	note E7, 12
	note D7, 12
	note E7, 12
	note D7, 24
	vol_env 4
	note E7, 24
	note D7, 24
	note G7, 20
	note A7, 4
	vol_env 1
	note G7, 24
	loop 0, music_ant_information_200
	jump music_ant_information_1CD
music_ant_information_247:
	instrument 17
	transpose 2
	pitch_env 0
	volume 72, 88
	fine_tune 215
music_ant_information_252:
	call music_ant_information_0AF
	call music_ant_information_0DA
	vol_env 1
	note C8, 12
	call music_ant_information_0DA
	jump music_ant_information_252
music_ant_information_262:
	transpose 0
	vol_env 2
	pitch_env 0
	fine_tune 0
music_ant_information_26A:
	volume 96, 96
	instrument 13
	note C7, 4
	note C7, 4
	note C7, 4
	loop_set 0, 7
music_ant_information_278:
	volume 120, 72
	instrument 13
	note C7, 12
	volume 72, 120
	instrument 7
	note C7, 12
	loop 0, music_ant_information_278
	instrument 4
	volume 120, 72
	note C8, 2
	note A7, 2
	volume 96, 96
	note F7, 4
	note F7, 4
	volume 72, 120
	note D7, 8
	note D7, 4
	call music_ant_information_2AC
	note C7, 12
	call music_ant_information_2AC
	jump music_ant_information_26A
music_ant_information_2AC:
	call music_ant_information_2FB
	volume 96, 96
	instrument 15
	note C7, 8
	volume 120, 120
	instrument 19
	note C7, 1
	note G7, 1
	note A6, 1
	note D7, 1
	instrument 10
	note C7, 8
	volume 96, 96
	instrument 15
	note C7, 4
	call music_ant_information_2FB
	volume 96, 96
	instrument 15
	note C7, 8
	volume 120, 120
	instrument 19
	note A6, 1
	note E6, 1
	note F6, 1
	note B6, 1
	instrument 10
	note A6, 8
	volume 96, 96
	instrument 15
	note E7, 4
	call music_ant_information_2FB
	volume 96, 96
	instrument 15
	note A6, 12
	ret
music_ant_information_2FB:
	loop_set 0, 3
music_ant_information_2FE:
	vol_env 1
	volume 56, 56
	instrument 5
	note D7, 8
	volume 40, 40
	note D7, 4
	vol_env 2
	volume 96, 96
	instrument 18
	note C7, 8
	vol_env 1
	instrument 5
	volume 40, 40
	note D7, 4
	loop 0, music_ant_information_2FE
	ret
music_ant_information_323:
	instrument 8
	pitch_env 0
	volume 103, 103
	fine_tune 205
music_ant_information_32C:
	rest 12
	volume 0, 0
	call music_ant_information_0AF
	call music_ant_information_0DA
	volume 87, 87
	vol_env 1
	transpose 7
	note C8, 4
	note G7, 4
	note C8, 4
	note E8, 4
	note D8, 4
	note C8, 4
	note D8, 4
	note B7, 4
	note A7, 4
	note G7, 4
	note A7, 4
	note G7, 4
	note F7, 4
	note E7, 4
	note D7, 4
	note E7, 4
	note D7, 4
	note C7, 4
	note D7, 4
	note C7, 4
	note A6, 4
	note G6, 4
	note A6, 4
	note G6, 4
	note F6, 4
	note A6, 4
	note B6, 4
	note C7, 4
	note D7, 4
	note E7, 4
	note F7, 4
	note G7, 4
	note A7, 4
	note B7, 4
	note D8, 4
	note C8, 4
	note D7, 4
	note E7, 4
	note F7, 4
	note G7, 4
	note A7, 4
	note B7, 4
	note G7, 4
	note D8, 4
	note C8, 4
	note B7, 4
	note A7, 4
	note G7, 4
	note C8, 4
	note G7, 4
	note C7, 4
	note C8, 4
	note G7, 4
	note C7, 4
	note E8, 12
	note D8, 12
	note D7, 8
	note G7, 4
	note D7, 8
	note G7, 4
	note C7, 12
	jump music_ant_information_32C
music_ant_information_end:
