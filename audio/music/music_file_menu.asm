; music_file_menu (song $07)  ROM $08:BF01, 851 bytes. slot $10: system/save menu ("Saving, please wait")
music_file_menu:
	.word music_file_menu_end - music_file_menu_hdr
music_file_menu_hdr:
	.word music_file_menu_010 - music_file_menu_hdr	; track 0 (voice 0)
	.word music_file_menu_0FC - music_file_menu_hdr	; track 1 (voice 1)
	.word music_file_menu_1AF - music_file_menu_hdr	; track 2 (voice 2)
	.word music_file_menu_262 - music_file_menu_hdr	; track 3 (voice 3)
	.word music_file_menu_273 - music_file_menu_hdr	; track 4 (voice 4)
	.word music_file_menu_286 - music_file_menu_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_file_menu_010:
	tempo 112
	player_vol 144
	instrument 17
	transpose -1
	vol_env 4
	pitch_env 0
	volume 96, 96
	fine_tune 175
music_file_menu_021:
	call music_file_menu_0DB
	call music_file_menu_0DB
	note A6, 8
	note A6, 4
	note Fs6, 8
	note Fs6, 4
	note E6, 8
	note E6, 4
	note Fs6, 8
	note Gs6, 4
	note A6, 12
	rest 24
	note A6, 4
	note B6, 4
	note Cs7, 4
	note D7, 8
	note D7, 4
	note Fs7, 8
	note D7, 4
	note Fs7, 8
	note Gs7, 4
	rest 8
	note A7, 4
	note A7, 8
	note A7, 4
	note A7, 8
	note A7, 4
	note Gs7, 12
	note Fs7, 12
	note A6, 8
	note A6, 4
	note Cs7, 8
	note A6, 4
	note Cs7, 8
	note D7, 4
	rest 8
	note E7, 4
	note E7, 8
	note E7, 4
	note E7, 8
	note E7, 4
	note D7, 12
	note Cs7, 12
	note D7, 8
	note D7, 4
	note Fs7, 8
	note D7, 4
	note Fs7, 8
	note Gs7, 4
	rest 8
	note A7, 4
	note A7, 8
	note A7, 4
	note A7, 8
	note A7, 4
	note Gs7, 12
	note Fs7, 12
	note A6, 8
	note A6, 4
	note Cs7, 8
	note A6, 4
	note Cs7, 8
	note D7, 4
	rest 8
	note E7, 4
	note A6, 8
	note A6, 4
	note Gs6, 8
	note Fs6, 4
	note Fs6, 8
	note Fs6, 4
	note Fs6, 8
	note Fs6, 4
	note D7, 8
	note D7, 4
	note Fs7, 8
	note Fs7, 4
	note A7, 8
	note A7, 4
	note D7, 8
	note D7, 4
	note E7, 8
	note E7, 4
	note Gs7, 8
	note Gs7, 4
	note B7, 8
	note B7, 4
	note E7, 8
	note E7, 4
	call music_file_menu_0DB
	jump music_file_menu_021
music_file_menu_0DB:
	note A6, 8
	note A6, 4
	note Cs7, 8
	note Cs7, 4
	note D7, 8
	note D7, 4
	note Ds7, 8
	note Ds7, 4
	note E7, 8
	note E7, 4
	note D7, 8
	note D7, 4
	note Cs7, 8
	note Cs7, 4
	note B6, 8
	note B6, 4
	ret
music_file_menu_0FC:
	volume 120, 72
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose -2
music_file_menu_107:
	call music_file_menu_10D
	jump music_file_menu_107
music_file_menu_10D:
	loop_set 0, 2
music_file_menu_110:
	vol_env 8
	rest 8
	note A8, 4
	rest 8
	note A8, 4
	note Gs8, 12
	note Gs8, 12
	note Fs8, 12
	note Fs8, 8
	note Gs8, 4
	note Cs9, 12
	note B8, 12
	loop 0, music_file_menu_110
	rest 8
	vol_env 1
	note A8, 4
	note A8, 8
	note A8, 4
	vol_env 8
	note Cs9, 12
	note B8, 12
	note A8, 12
	note Cs9, 12
	note D9, 12
	note E9, 12
	vol_env 4
	note D8, 24
	note A8, 24
	note Gs8, 24
	note E8, 24
	vol_env 8
	rest 8
	note A7, 4
	note A7, 12
	note B7, 12
	note A7, 12
	rest 8
	note A7, 4
	note A7, 8
	vol_env 4
	note B7, 28
	vol_env 4
	note D8, 24
	note A8, 24
	note Gs8, 24
	note E8, 24
	vol_env 8
	rest 8
	note A7, 4
	note A7, 12
	note B7, 12
	note A7, 12
	note A7, 8
	note A7, 4
	note Gs7, 8
	vol_env 4
	note Fs7, 28
	rest 8
	note A8, 4
	rest 12
	note A8, 24
	rest 8
	note B8, 4
	rest 12
	note B8, 24
	vol_env 8
	rest 8
	note E8, 4
	note Ds8, 8
	note Cs8, 4
	note B7, 8
	note Cs8, 4
	note Ds8, 8
	note Fs8, 4
	note E8, 12
	note A7, 12
	note Gs7, 12
	note Fs7, 12
	ret
music_file_menu_1AF:
	volume 72, 120
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -2
music_file_menu_1BC:
	call music_file_menu_1C2
	jump music_file_menu_1BC
music_file_menu_1C2:
	loop_set 0, 2
music_file_menu_1C5:
	rest 8
	note E8, 4
	rest 8
	note E8, 4
	note E8, 12
	note E8, 12
	note D8, 12
	note D8, 8
	note E8, 4
	note Gs8, 12
	note Fs8, 12
	loop 0, music_file_menu_1C5
	vol_env 1
	rest 8
	note E8, 4
	note E8, 8
	note E8, 4
	vol_env 8
	note Gs8, 12
	note Fs8, 12
	note E8, 12
	note Gs8, 12
	note A8, 12
	note B8, 12
	vol_env 4
	note Fs8, 24
	note D9, 24
	note Cs9, 24
	note A8, 24
	vol_env 8
	rest 8
	note Cs8, 4
	note D8, 12
	note E8, 12
	note Cs8, 12
	rest 8
	note Cs8, 4
	note D8, 8
	vol_env 4
	note E8, 28
	vol_env 4
	note Fs8, 24
	note D9, 24
	note Cs9, 24
	note A8, 24
	vol_env 8
	rest 8
	note Cs8, 4
	note D8, 12
	note E8, 12
	note Cs8, 12
	note E7, 8
	note E7, 4
	note Ds7, 8
	vol_env 4
	note Cs7, 28
	rest 8
	note D9, 4
	rest 12
	note D9, 24
	rest 8
	note E9, 4
	rest 12
	note E9, 24
	vol_env 8
	rest 8
	note A8, 4
	note Gs8, 8
	note Fs8, 4
	note E8, 8
	note Fs8, 4
	note Gs8, 8
	note B8, 4
	note A8, 12
	note D8, 12
	note Cs8, 12
	note B7, 12
	ret
music_file_menu_262:
	volume 104, 120
	instrument 14
	pitch_env 0
	fine_tune 125
	transpose -14
music_file_menu_26D:
	call music_file_menu_10D
	jump music_file_menu_26D
music_file_menu_273:
	volume 120, 88
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -14
music_file_menu_280:
	call music_file_menu_1C2
	jump music_file_menu_280
music_file_menu_286:
	pitch_env 0
	fine_tune 125
	vol_env 1
	transpose 0
music_file_menu_28E:
	loop_set 1, 2
music_file_menu_291:
	loop_set 0, 3
music_file_menu_294:
	call music_file_menu_33A
	loop 0, music_file_menu_294
	instrument 18
	volume 16, 16
	note C7, 8
	instrument 5
	volume 72, 72
	note C7, 4
	note C7, 8
	volume 64, 64
	note C7, 4
	loop 1, music_file_menu_291
	call music_file_menu_33A
	call music_file_menu_33A
	volume 96, 96
	instrument 6
	note C7, 12
	instrument 5
	volume 72, 72
	note C7, 12
	note C7, 12
	note C7, 8
	note C7, 4
	instrument 18
	loop_set 0, 13
music_file_menu_2D3:
	volume 16, 16
	note C7, 4
	volume 8, 8
	note C7, 4
	note C7, 4
	instrument 5
	volume 72, 72
	note C7, 4
	instrument 18
	volume 16, 16
	note C7, 4
	instrument 5
	volume 72, 72
	note C7, 4
	loop 0, music_file_menu_2D3
	volume 16, 16
	note C7, 4
	volume 8, 8
	note C7, 4
	note C7, 4
	instrument 5
	volume 72, 72
	note C7, 8
	note C7, 4
	note C7, 8
	note C7, 4
	note C7, 8
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	loop_set 0, 7
music_file_menu_324:
	call music_file_menu_33A
	loop 0, music_file_menu_324
	instrument 5
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 8
	note C7, 4
	jump music_file_menu_28E
music_file_menu_33A:
	instrument 18
	volume 16, 16
	note C7, 8
	volume 8, 8
	note C7, 4
	instrument 5
	volume 72, 72
	note C7, 8
	volume 64, 64
	note C7, 4
	ret
music_file_menu_end:
