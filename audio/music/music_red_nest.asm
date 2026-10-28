; music_red_nest (song $02)  ROM $08:A3CF, 345 bytes. slot $06: underground view of the red colony
music_red_nest:
	.word music_red_nest_end - music_red_nest_hdr
music_red_nest_hdr:
	.word music_red_nest_010 - music_red_nest_hdr	; track 0 (voice 0)
	.word music_red_nest_033 - music_red_nest_hdr	; track 1 (voice 1)
	.word music_red_nest_058 - music_red_nest_hdr	; track 2 (voice 2)
	.word music_red_nest_07B - music_red_nest_hdr	; track 3 (voice 3)
	.word music_red_nest_0DB - music_red_nest_hdr	; track 4 (voice 4)
	.word music_red_nest_112 - music_red_nest_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_red_nest_010:
	tempo 80
	player_vol 176
	instrument 17
	transpose 11
	vol_env 2
	pitch_env 0
	volume 104, 104
	fine_tune 175
music_red_nest_021:
	loop_set 0, 12
music_red_nest_024:
	note G5, 6
	note G5, 6
	rest 36
	loop 0, music_red_nest_024
	rest 48
	jump music_red_nest_021
music_red_nest_033:
	instrument 18
	vol_env 2
	transpose 12
music_red_nest_039:
	volume 56, 0
	note C7, 3
	volume 16, 0
	note C7, 3
	note C7, 3
	note C7, 3
	volume 0, 56
	note C7, 3
	volume 0, 16
	note C7, 3
	note C7, 3
	note C7, 3
	jump music_red_nest_039
music_red_nest_058:
	instrument 20
	transpose -1
	vol_env 2
	pitch_env 0
	fine_tune 210
	volume 0, 0
music_red_nest_065:
	loop_set 0, 12
music_red_nest_068:
	vol_slide 36, 120, 120
	note G6, 36
	vol_slide 12, 0, 64
	note G6, 12
	loop 0, music_red_nest_068
	jump music_red_nest_065
music_red_nest_07B:
	transpose 0
	pitch_env 0
	fine_tune 175
	vol_env 4
	rest 192
music_red_nest_085:
	loop_set 1, 2
music_red_nest_088:
	loop_set 0, 4
music_red_nest_08B:
	volume 120, 72
	instrument 21
	note A6, 12
	volume 72, 120
	instrument 22
	note A6, 12
	loop 0, music_red_nest_08B
	loop_set 0, 2
music_red_nest_0A0:
	instrument 6
	volume 127, 127
	note A6, 6
	note A6, 6
	volume 72, 120
	instrument 22
	note A6, 12
	volume 120, 72
	instrument 21
	note A6, 12
	instrument 22
	volume 72, 120
	note A6, 12
	loop 0, music_red_nest_0A0
	loop 1, music_red_nest_088
	rest 30
	volume 120, 72
	instrument 21
	note A6, 3
	note A6, 3
	instrument 22
	volume 72, 120
	note A6, 12
	jump music_red_nest_085
music_red_nest_0DB:
	instrument 20
	transpose -1
	vol_env 2
	pitch_env 0
	fine_tune 210
	rest 192
	volume 0, 0
music_red_nest_0EA:
	loop_set 1, 4
music_red_nest_0ED:
	vol_slide 72, 120, 120
	loop_set 0, 12
music_red_nest_0F4:
	note Cs8, 3
	note D8, 3
	loop 0, music_red_nest_0F4
	vol_slide 12, 64, 0
	loop_set 0, 12
music_red_nest_103:
	note Cs8, 3
	note D8, 3
	loop 0, music_red_nest_103
	loop 1, music_red_nest_0ED
	jump music_red_nest_0EA
music_red_nest_112:
	instrument 7
	transpose 2
	pitch_env 0
	volume 80, 80
	fine_tune 215
	rest 192
music_red_nest_11F:
	loop_set 0, 2
music_red_nest_122:
	vol_env 2
	note G6, 6
	note Cs7, 6
	note D7, 6
	note Ds7, 6
	note D7, 6
	note As6, 6
	note Ds7, 6
	note D7, 6
	note G7, 6
	note Fs7, 6
	note D7, 6
	note Ds7, 6
	note D7, 6
	note G7, 6
	note Fs7, 6
	note D7, 6
	note D6, 6
	note D6, 6
	rest 36
	note D6, 6
	note D6, 6
	rest 36
	loop 0, music_red_nest_122
	rest 48
	jump music_red_nest_11F
music_red_nest_end:
