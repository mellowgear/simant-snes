; music_behavior_control (song $05)  ROM $08:A96A, 455 bytes. slot $0C: Behavior Control panel
music_behavior_control:
	.word music_behavior_control_end - music_behavior_control_hdr
music_behavior_control_hdr:
	.word music_behavior_control_010 - music_behavior_control_hdr	; track 0 (voice 0)
	.word music_behavior_control_058 - music_behavior_control_hdr	; track 1 (voice 1)
	.word music_behavior_control_06B - music_behavior_control_hdr	; track 2 (voice 2)
	.word music_behavior_control_12A - music_behavior_control_hdr	; track 3 (voice 3)
	.word music_behavior_control_0B5 - music_behavior_control_hdr	; track 4 (voice 4)
	.word music_behavior_control_1B4 - music_behavior_control_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_behavior_control_010:
	tempo 63
	player_vol 176
	instrument 14
	pitch_env 0
	volume 120, 120
	fine_tune 125
	vol_env 1
	transpose 10
music_behavior_control_021:
	loop_set 0, 8
music_behavior_control_024:
	note C6, 6
	note G5, 3
	note G5, 3
	loop 0, music_behavior_control_024
	loop_set 0, 8
music_behavior_control_031:
	note D6, 6
	note A5, 3
	note A5, 3
	loop 0, music_behavior_control_031
	loop_set 0, 8
music_behavior_control_03E:
	note E6, 6
	note C6, 3
	note C6, 3
	loop 0, music_behavior_control_03E
	loop_set 0, 8
music_behavior_control_04B:
	note D6, 6
	note A5, 3
	note A5, 3
	loop 0, music_behavior_control_04B
	jump music_behavior_control_021
music_behavior_control_058:
	instrument 7
	transpose 2
	pitch_env 0
	volume 16, 96
	fine_tune 215
	vol_env 1
music_behavior_control_065:
	call music_behavior_control_13D
	jump music_behavior_control_065
music_behavior_control_06B:
	transpose 0
	pitch_env 0
	fine_tune 0
	vol_env 1
music_behavior_control_073:
	loop_set 0, 15
music_behavior_control_076:
	volume 120, 40
	instrument 6
	note A6, 6
	volume 40, 120
	instrument 13
	note C7, 3
	note C7, 3
	volume 120, 40
	instrument 5
	note A6, 6
	volume 40, 120
	instrument 13
	note C7, 3
	note C7, 3
	loop 0, music_behavior_control_076
	volume 120, 40
	instrument 13
	note C7, 3
	note C7, 3
	note C7, 3
	note C7, 3
	volume 40, 120
	instrument 5
	note A6, 6
	note A6, 3
	note A6, 3
	jump music_behavior_control_073
music_behavior_control_0B5:
	instrument 19
	vol_env 1
	pitch_env 0
	fine_tune 210
	transpose 0
music_behavior_control_0BF:
	volume 120, 8
	loop_set 0, 4
music_behavior_control_0C5:
	note C8, 3
	note C8, 3
	note G8, 3
	note G8, 3
	note C8, 3
	note C8, 3
	note E8, 3
	note E8, 3
	loop 0, music_behavior_control_0C5
	volume 8, 120
	loop_set 0, 4
music_behavior_control_0DF:
	note D8, 3
	note D8, 3
	note A8, 3
	note A8, 3
	note D8, 3
	note D8, 3
	note F8, 3
	note F8, 3
	loop 0, music_behavior_control_0DF
	volume 120, 8
	loop_set 0, 4
music_behavior_control_0F9:
	note E8, 3
	note E8, 3
	note C8, 3
	note C8, 3
	note E8, 3
	note E8, 3
	note G8, 3
	note G8, 3
	loop 0, music_behavior_control_0F9
	volume 8, 120
	loop_set 0, 4
music_behavior_control_113:
	note D8, 3
	note D8, 3
	note G7, 3
	note G7, 3
	note D8, 3
	note D8, 3
	note F8, 3
	note F8, 3
	loop 0, music_behavior_control_113
	jump music_behavior_control_0BF
music_behavior_control_12A:
	instrument 14
	pitch_env 0
	volume 120, 81
	fine_tune 125
	vol_env 1
	transpose 10
music_behavior_control_137:
	call music_behavior_control_13D
	jump music_behavior_control_137
music_behavior_control_13D:
	rest 6
	note C8, 6
	note C8, 12
	note B7, 3
	note C8, 6
	note C8, 18
	note E8, 3
	note D8, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 3
	note B7, 3
	note C8, 3
	note E8, 6
	note C8, 21
	note D8, 6
	note A7, 12
	note D8, 3
	note D8, 6
	note A7, 21
	note Fs8, 6
	rest 6
	note E8, 6
	rest 6
	note D8, 6
	note A7, 18
	note E8, 6
	note C8, 12
	note E8, 3
	note E8, 6
	note C8, 3
	rest 15
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note F8, 3
	note G8, 3
	note G8, 6
	note C8, 21
	note F8, 6
	note E8, 6
	note D8, 6
	note C8, 3
	note B7, 6
	note A7, 3
	note D8, 6
	note F8, 12
	note E8, 6
	note F8, 6
	note G8, 6
	note D8, 3
	note F8, 6
	note E8, 3
	note D8, 6
	note D8, 6
	ret
music_behavior_control_1B4:
	instrument 14
	pitch_env 0
	volume 100, 100
	fine_tune 125
	vol_env 1
	transpose 5
music_behavior_control_1C1:
	call music_behavior_control_13D
	jump music_behavior_control_1C1
music_behavior_control_end:
