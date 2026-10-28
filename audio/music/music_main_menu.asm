; music_main_menu (song $30)  ROM $08:E97D, 891 bytes. set 0 slot $08: main menu (Full Game / Scenario / Tutorial / Ant Information)
music_main_menu:
	.word music_main_menu_end - music_main_menu_hdr
music_main_menu_hdr:
	.word music_main_menu_010 - music_main_menu_hdr	; track 0 (voice 0)
	.word music_main_menu_0F4 - music_main_menu_hdr	; track 1 (voice 1)
	.word music_main_menu_1C8 - music_main_menu_hdr	; track 2 (voice 2)
	.word music_main_menu_1DD - music_main_menu_hdr	; track 3 (voice 3)
	.word music_main_menu_2C1 - music_main_menu_hdr	; track 4 (voice 4)
	.word music_main_menu_2D1 - music_main_menu_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_main_menu_010:
	tempo 110
	player_vol 144
	instrument 8
	transpose -5
	vol_env 2
	pitch_env 0
	volume 127, 127
	fine_tune 205
music_main_menu_021:
	vol_env 1
	loop_set 0, 3
music_main_menu_026:
	note C7, 8
	note C7, 4
	note E7, 8
	note E7, 4
	note G7, 8
	note G7, 4
	note C7, 8
	note C7, 4
	note G6, 8
	note G6, 4
	note B6, 8
	note B6, 4
	note D7, 8
	note D7, 4
	note G6, 8
	note G6, 4
	loop 0, music_main_menu_026
	note F7, 8
	note F7, 4
	note A7, 8
	note A7, 4
	note C8, 8
	note C8, 4
	note D8, 8
	note D8, 4
	note C8, 12
	note Gs6, 8
	vol_env 2
	note G6, 28
	vol_env 1
	call music_main_menu_0A5
	note G6, 8
	note G6, 4
	note B6, 8
	note B6, 4
	note C7, 8
	note C7, 4
	note Cs7, 8
	note Cs7, 4
	note D7, 8
	note D7, 4
	note E7, 8
	note E7, 4
	note F7, 8
	note F7, 4
	note G7, 8
	note G7, 4
	call music_main_menu_0A5
	rest 8
	vol_env 8
	note G6, 12
	note A6, 4
	note C7, 12
	note E7, 12
	note G6, 12
	note B6, 8
	note C7, 16
	note G6, 4
	note A6, 4
	note B6, 4
	jump music_main_menu_021
music_main_menu_0A5:
	loop_set 0, 2
music_main_menu_0A8:
	note F6, 8
	note F6, 4
	note A6, 8
	note A6, 4
	note C7, 8
	note C7, 4
	note F6, 8
	note F6, 4
	loop 0, music_main_menu_0A8
	loop_set 0, 2
music_main_menu_0BF:
	note E6, 8
	note E6, 4
	note G6, 8
	note G6, 4
	note C7, 8
	note C7, 4
	note E6, 8
	note E6, 4
	loop 0, music_main_menu_0BF
	note D7, 8
	note D7, 4
	note C7, 8
	note C7, 4
	note B6, 8
	note B6, 4
	note A6, 8
	note A6, 4
	note G6, 8
	note G6, 4
	note F6, 8
	note F6, 4
	note E6, 8
	note E6, 4
	note D6, 8
	note D6, 4
	ret
music_main_menu_0F4:
	volume 127, 79
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -17
	fine_tune 210
music_main_menu_101:
	call music_main_menu_107
	jump music_main_menu_101
music_main_menu_107:
	call music_main_menu_1B5
	note C8, 20
	note B7, 4
	note C8, 12
	note B7, 8
	note C8, 4
	note D8, 20
	note E8, 4
	note D8, 12
	note B7, 12
	call music_main_menu_1B5
	note F7, 4
	note A7, 4
	note C8, 4
	note D8, 8
	note E8, 4
	note F8, 8
	note E8, 4
	note D8, 8
	note B7, 4
	note C8, 12
	note Gs7, 8
	note G7, 28
	call music_main_menu_178
	note G7, 12
	note G7, 12
	note G7, 24
	note G7, 4
	note A7, 4
	note B7, 4
	note C8, 4
	note Cs8, 4
	note D8, 4
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 4
	note A8, 4
	note G8, 4
	call music_main_menu_178
	rest 8
	note C8, 12
	note A7, 4
	note G7, 4
	note E7, 4
	note D7, 4
	note C7, 4
	note B6, 4
	note A6, 4
	note G6, 4
	note B6, 4
	note C7, 4
	note D8, 8
	note E8, 28
	ret
music_main_menu_178:
	note F7, 12
	note F7, 12
	note F7, 20
	note F7, 4
	rest 8
	note F7, 4
	rest 8
	note F7, 4
	note F7, 12
	note F7, 12
	note E7, 12
	note E7, 12
	note E7, 20
	note E7, 4
	rest 8
	note E7, 4
	rest 8
	note E7, 4
	note E7, 12
	note E7, 12
	note D7, 12
	note D7, 12
	note D7, 20
	note D7, 4
	rest 8
	note D7, 4
	rest 8
	note D7, 4
	note D7, 12
	note D7, 12
	ret
music_main_menu_1B5:
	note C8, 20
	note B7, 4
	note C8, 12
	note B7, 8
	note C8, 4
	note D8, 20
	note C8, 4
	note B7, 12
	note G7, 12
	ret
music_main_menu_1C8:
	volume 79, 127
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -12
	fine_tune 210
	rest 1
music_main_menu_1D7:
	call music_main_menu_107
	jump music_main_menu_1D7
music_main_menu_1DD:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 10
music_main_menu_1E5:
	call music_main_menu_1EB
	jump music_main_menu_1E5
music_main_menu_1EB:
	loop_set 1, 3
music_main_menu_1EE:
	vol_env 2
	loop_set 0, 2
music_main_menu_1F3:
	volume 112, 112
	vol_slide 12, 0, 0
	portamento 12, C8, C7
	loop 0, music_main_menu_1F3
	vol_env 1
	volume 112, 112
	note C8, 12
	vol_env 2
	vol_slide 12, 0, 0
	portamento 12, C8, C7
	vol_env 1
	volume 112, 112
	note D8, 8
	note D8, 4
	rest 8
	note D8, 4
	note E8, 12
	note D8, 12
	loop 1, music_main_menu_1EE
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	note E8, 12
	note D8, 12
	vol_env 4
	note C8, 24
	vol_env 2
	vol_slide 24, 0, 0
	portamento 24, G8, C8
	vol_env 1
	volume 96, 96
	call music_main_menu_276
	rest 8
	note G8, 4
	rest 8
	note G8, 4
	note A8, 12
	note G8, 12
	rest 8
	note G8, 4
	rest 8
	note G8, 4
	note G8, 12
	note G8, 12
	call music_main_menu_276
	note C9, 12
	note G8, 12
	note E8, 12
	note D8, 12
	note C8, 8
	note B7, 4
	note E8, 8
	note D8, 28
	ret
music_main_menu_276:
	vol_env 1
	note F8, 12
	note E8, 12
	note D8, 12
	note C8, 12
	note F8, 4
	note G8, 4
	note A8, 4
	note B8, 4
	note C8, 4
	note G8, 4
	note A8, 24
	note E8, 12
	note D8, 12
	note C8, 12
	note B7, 12
	note C8, 4
	note D8, 4
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 4
	note G8, 24
	note D8, 12
	note E8, 12
	note D8, 8
	note D8, 4
	rest 8
	note D8, 4
	rest 8
	note E8, 4
	rest 8
	note F8, 4
	rest 8
	note Fs8, 4
	rest 8
	note G8, 4
	ret
music_main_menu_2C1:
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose 5
	rest 1
music_main_menu_2CB:
	call music_main_menu_1EB
	jump music_main_menu_2CB
music_main_menu_2D1:
	transpose 3
	vol_env 8
music_main_menu_2D5:
	loop_set 0, 7
music_main_menu_2D8:
	volume 48, 16
	instrument 5
	call music_main_menu_374
	volume 48, 80
	instrument 18
	note C7, 8
	volume 48, 16
	instrument 5
	note C7, 4
	loop 0, music_main_menu_2D8
	volume 48, 80
	instrument 18
	call music_main_menu_374
	instrument 4
	note A7, 4
	note F7, 4
	note C7, 4
	loop_set 0, 4
music_main_menu_305:
	volume 48, 16
	instrument 5
	note C7, 8
	volume 24, 8
	note C7, 4
	volume 48, 80
	instrument 18
	note C7, 8
	volume 48, 16
	instrument 5
	note C7, 4
	loop 0, music_main_menu_305
	volume 48, 80
	instrument 18
	note C7, 4
	note C7, 4
	instrument 4
	note C7, 4
	instrument 18
	note C7, 8
	note C7, 4
	rest 4
	note C7, 4
	note C7, 4
	instrument 4
	volume 120, 8
	note F7, 4
	volume 64, 64
	note A7, 4
	volume 8, 120
	note C7, 4
	instrument 18
	volume 64, 64
	call music_main_menu_374
	volume 48, 80
	note C7, 8
	note C7, 4
	instrument 4
	note F7, 8
	note F7, 4
	volume 120, 8
	note A7, 4
	volume 64, 64
	note A7, 4
	volume 8, 120
	note C7, 4
	jump music_main_menu_2D5
music_main_menu_374:
	note C7, 4
	note C7, 4
	note C7, 4
	ret
music_main_menu_end:
