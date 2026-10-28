; music_surface_set7 (song $13)  ROM $08:D804, 1557 bytes. slot $16 of set 7: surface (tutorial, scenario run b1)
music_surface_set7:
	.word music_surface_set7_end - music_surface_set7_hdr
music_surface_set7_hdr:
	.word music_surface_set7_044 - music_surface_set7_hdr	; track 0 (voice 0)
	.word music_surface_set7_176 - music_surface_set7_hdr	; track 1 (voice 1)
	.word music_surface_set7_23E - music_surface_set7_hdr	; track 2 (voice 2)
	.word music_surface_set7_373 - music_surface_set7_hdr	; track 3 (voice 3)
	.word music_surface_set7_50E - music_surface_set7_hdr	; track 4 (voice 4)
	.word music_surface_set7_521 - music_surface_set7_hdr	; track 5 (voice 5)
	.word music_surface_set7_010 - music_surface_set7_hdr	; track 6 (voice 6)
	.word music_surface_set7_02A - music_surface_set7_hdr	; track 7 (voice 7)
music_surface_set7_010:
	volume 47, 47
	vol_env 2
	instrument 0
music_surface_set7_017:
	note C7, 30
	note C7, 18
	note C7, 15
	note C7, 10
	note C7, 10
	note C7, 5
	note C7, 40
	rest 120
	jump music_surface_set7_017
music_surface_set7_02A:
	volume 39, 39
	vol_env 2
	instrument 0
music_surface_set7_031:
	note Cs7, 5
	note Cs7, 10
	note B6, 20
	note C7, 8
	note B6, 12
	note Cs7, 5
	note Cs7, 7
	rest 60
	jump music_surface_set7_031
music_surface_set7_044:
	tempo 80
	player_vol 144
	instrument 23
	fine_tune 120
	transpose -2
	volume 80, 80
music_surface_set7_051:
	call music_surface_set7_057
	jump music_surface_set7_051
music_surface_set7_057:
	loop_set 1, 2
music_surface_set7_05A:
	loop_set 0, 2
music_surface_set7_05D:
	call music_surface_set7_15B
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 6
	note B7, 6
	note A7, 2
	note B7, 2
	note A7, 2
	note B7, 2
	note A7, 2
	note B7, 2
	vol_env 8
	note A7, 12
	call music_surface_set7_15B
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note C9, 6
	note B8, 6
	note A8, 3
	note G8, 3
	note Fs8, 3
	note A8, 3
	vol_env 8
	note G8, 12
	loop 0, music_surface_set7_05D
	call music_surface_set7_146
	vol_env 4
	note C7, 3
	note D7, 3
	note E7, 3
	note Fs7, 3
	note G7, 18
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	vol_env 11
	note D8, 48
	call music_surface_set7_146
	vol_env 4
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 18
	note A8, 3
	note B8, 3
	note C9, 3
	note B8, 3
	note A8, 3
	note B8, 3
	vol_env 11
	note G8, 48
	loop 1, music_surface_set7_05A
	loop_set 0, 2
music_surface_set7_0E0:
	vol_env 1
	call music_surface_set7_135
	note Fs8, 6
	vol_env 8
	note D8, 12
	vol_env 1
	note E8, 6
	note C8, 6
	note E8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	note D8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	note D8, 3
	note C9, 3
	note B8, 3
	note A8, 3
	call music_surface_set7_135
	note D8, 6
	vol_env 8
	note D9, 12
	vol_env 1
	note C8, 3
	note B7, 3
	note A7, 3
	note E8, 3
	note D8, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note E8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	vol_env 8
	note G8, 12
	loop 0, music_surface_set7_0E0
	ret
music_surface_set7_135:
	vol_env 1
	note G8, 6
	note D8, 6
	note G8, 3
	note A8, 3
	note B8, 3
	note G8, 3
	note A8, 6
	ret
music_surface_set7_146:
	vol_env 4
	note C8, 18
	note B7, 6
	note A7, 6
	note G7, 6
	note E8, 6
	note Fs8, 3
	note G8, 3
	vol_env 11
	note D8, 48
	ret
music_surface_set7_15B:
	vol_env 1
	note D8, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 6
	note G8, 6
	note Fs8, 3
	note E8, 3
	note D8, 3
	note E8, 3
	note D8, 6
	note B7, 6
	ret
music_surface_set7_176:
	instrument 17
	transpose -1
	vol_env 4
	pitch_env 0
	volume 127, 127
	fine_tune 175
music_surface_set7_183:
	loop_set 1, 2
music_surface_set7_186:
	loop_set 0, 2
music_surface_set7_189:
	note D7, 12
	note G6, 12
	note G7, 12
	note D7, 12
	note E7, 12
	note C7, 12
	note B6, 12
	note A6, 12
	note D7, 12
	note G6, 12
	note G7, 12
	note D7, 12
	note C7, 12
	note G6, 12
	note A6, 12
	note G6, 12
	loop 0, music_surface_set7_189
	call music_surface_set7_225
	call music_surface_set7_20C
	call music_surface_set7_225
	call music_surface_set7_1F3
	call music_surface_set7_225
	call music_surface_set7_20C
	call music_surface_set7_1F3
	call music_surface_set7_20C
	loop 1, music_surface_set7_186
	loop_set 0, 2
music_surface_set7_1CC:
	note G6, 12
	note B6, 12
	note D7, 12
	note G6, 12
	note C7, 12
	note E7, 12
	note G7, 12
	note C7, 12
	note G6, 12
	note B6, 12
	note D7, 12
	note G6, 12
	note D7, 12
	note F7, 12
	note A7, 12
	note G7, 12
	loop 0, music_surface_set7_1CC
	jump music_surface_set7_183
music_surface_set7_1F3:
	note D7, 6
	note D7, 3
	note D7, 3
	note Fs7, 6
	note Fs7, 3
	note Fs7, 3
	note G7, 6
	note G7, 3
	note G7, 3
	note A7, 6
	note A7, 3
	note A7, 3
	ret
music_surface_set7_20C:
	note G6, 6
	note G6, 3
	note G6, 3
	note B6, 6
	note B6, 3
	note B6, 3
	note C7, 6
	note C7, 3
	note C7, 3
	note D7, 6
	note D7, 3
	note D7, 3
	ret
music_surface_set7_225:
	note C7, 6
	note C7, 3
	note C7, 3
	note E7, 6
	note E7, 3
	note E7, 3
	note Fs7, 6
	note Fs7, 3
	note Fs7, 3
	note G7, 6
	note G7, 3
	note G7, 3
	ret
music_surface_set7_23E:
	instrument 24
	transpose -5
	pitch_env 0
	volume 127, 127
	fine_tune 205
music_surface_set7_249:
	vol_env 1
	loop_set 1, 2
music_surface_set7_24E:
	loop_set 0, 2
music_surface_set7_251:
	call music_surface_set7_362
	note C8, 6
	note A7, 6
	note G8, 6
	note B7, 6
	note A7, 6
	note D7, 6
	note D8, 6
	note A7, 6
	call music_surface_set7_362
	note C8, 6
	note A7, 6
	note G8, 6
	note B7, 6
	note C8, 6
	note A7, 6
	note B7, 6
	note G7, 6
	loop 0, music_surface_set7_251
	call music_surface_set7_333
	note E8, 6
	note Fs8, 6
	note D8, 6
	note G8, 6
	note D8, 6
	note A8, 6
	note D8, 6
	note B8, 6
	note D8, 6
	call music_surface_set7_333
	note A8, 6
	note G8, 6
	note D8, 6
	note A8, 6
	note D8, 6
	note C9, 6
	note B8, 6
	note A8, 6
	note G8, 6
	loop 1, music_surface_set7_24E
	loop_set 1, 2
music_surface_set7_2AC:
	vol_env 1
	note B7, 6
	note G7, 6
	note D8, 6
	note B7, 6
	vol_env 8
	loop_set 0, 3
music_surface_set7_2BB:
	note D8, 2
	note E8, 2
	loop 0, music_surface_set7_2BB
	note D8, 6
	note B7, 6
	vol_env 1
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	note G8, 3
	note Fs7, 3
	vol_env 4
	loop_set 0, 3
music_surface_set7_2DE:
	note D8, 2
	note E8, 2
	loop 0, music_surface_set7_2DE
	note D8, 12
	vol_env 1
	note B7, 3
	note A7, 3
	note G7, 3
	note Fs7, 3
	note E8, 3
	note D8, 3
	note C8, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	vol_env 4
	note G8, 6
	note G8, 6
	loop_set 0, 3
music_surface_set7_30B:
	note A7, 2
	note B7, 2
	loop 0, music_surface_set7_30B
	vol_env 1
	note A8, 6
	note A8, 6
	vol_env 4
	loop_set 0, 3
music_surface_set7_31E:
	note Fs7, 2
	note G7, 2
	loop 0, music_surface_set7_31E
	vol_env 4
	note G8, 6
	note G8, 6
	loop 1, music_surface_set7_2AC
	jump music_surface_set7_249
music_surface_set7_333:
	note C8, 6
	note A7, 6
	note G8, 6
	note D8, 6
	note Fs8, 6
	note D8, 6
	note E8, 6
	note D8, 6
	note A8, 6
	note D8, 6
	note B8, 6
	note D8, 6
	note C9, 6
	note D8, 6
	note A8, 6
	note D8, 6
	note E8, 6
	note C8, 6
	note G8, 6
	note C8, 6
	note A8, 6
	note C8, 6
	note G8, 6
	ret
music_surface_set7_362:
	note D8, 6
	note G7, 6
	note G8, 6
	note D8, 6
	note Fs8, 6
	note E8, 6
	note D8, 6
	note B7, 6
	ret
music_surface_set7_373:
	instrument 14
	pitch_env 1
	fine_tune 125
	transpose 10
	vol_env 1
music_surface_set7_37D:
	loop_set 1, 2
music_surface_set7_380:
	volume 119, 119
	loop_set 0, 2
music_surface_set7_386:
	call music_surface_set7_4CF
	call music_surface_set7_4F4
	call music_surface_set7_4CF
	call music_surface_set7_501
	loop 0, music_surface_set7_386
	volume 80, 80
	call music_surface_set7_48E
	call music_surface_set7_3B2
	call music_surface_set7_48E
	call music_surface_set7_3F3
	loop 1, music_surface_set7_380
	call music_surface_set7_42F
	call music_surface_set7_42F
	jump music_surface_set7_37D
music_surface_set7_3B2:
	note C8, 3
	note B7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	rest 3
	note C8, 3
	rest 3
	note E8, 3
	note C8, 3
	note G8, 3
	note C8, 3
	note A8, 3
	note G8, 3
	note Fs8, 3
	note E8, 3
	note D8, 3
	note E8, 3
	note D8, 3
	note B7, 3
	note G8, 3
	note Fs8, 3
	note E8, 3
	note D8, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 3
	note E8, 3
	note Fs8, 3
	note G8, 3
	note D8, 3
	ret
music_surface_set7_3F3:
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 3
	note Fs8, 3
	note D8, 3
	note E8, 3
	note Fs7, 3
	loop_set 0, 6
music_surface_set7_406:
	note G8, 2
	note A8, 2
	loop 0, music_surface_set7_406
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	note B8, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note A8, 3
	note G8, 3
	ret
music_surface_set7_42F:
	note B7, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 6
	note G7, 6
	note G8, 3
	note Fs8, 3
	note E8, 3
	note Fs8, 3
	note D8, 12
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 6
	note G8, 6
	note A7, 3
	note B7, 3
	note C8, 3
	note Cs8, 3
	note D8, 12
	note B7, 3
	note C8, 3
	note B7, 3
	note A7, 3
	note G7, 6
	note G7, 6
	note G8, 3
	note Fs8, 3
	note E8, 3
	note Fs8, 3
	note D8, 12
	note C7, 3
	note D7, 3
	note E7, 3
	note Fs7, 3
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note A8, 3
	note G8, 6
	note G8, 6
	ret
music_surface_set7_48E:
	note C8, 3
	note D8, 3
	note E8, 3
	note F8, 3
	note G8, 3
	rest 3
	note G8, 3
	rest 3
	note A8, 3
	note D8, 3
	note B8, 3
	note D8, 3
	note C9, 3
	note B8, 3
	note A8, 3
	note G8, 3
	note D8, 3
	note E8, 3
	note Fs8, 3
	note G8, 3
	note A8, 3
	note B8, 3
	note C9, 3
	note D9, 3
	note C9, 3
	note B8, 3
	note A8, 3
	note G8, 3
	note Fs8, 3
	note A8, 3
	note G8, 3
	note D8, 3
	ret
music_surface_set7_4CF:
	note G7, 6
	note G7, 6
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 6
	note D8, 6
	note E8, 3
	note D8, 3
	note C8, 3
	note B7, 3
	note C8, 6
	note C8, 6
	note C8, 3
	note D8, 3
	note E8, 3
	note G8, 3
	ret
music_surface_set7_4F4:
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note A7, 6
	note A7, 6
	ret
music_surface_set7_501:
	note A8, 3
	note D8, 3
	note B8, 3
	note A8, 3
	note G8, 6
	note G8, 6
	ret
music_surface_set7_50E:
	instrument 24
	transpose -5
	pitch_env 0
	volume 88, 88
	fine_tune 205
	vol_env 4
music_surface_set7_51B:
	call music_surface_set7_057
	jump music_surface_set7_51B
music_surface_set7_521:
	vol_env 2
	transpose 3
music_surface_set7_525:
	loop_set 1, 2
music_surface_set7_528:
	loop_set 0, 4
music_surface_set7_52B:
	call music_surface_set7_5F1
	call music_surface_set7_5F1
	call music_surface_set7_5F1
	volume 32, 32
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	instrument 13
	volume 108, 108
	note C7, 6
	note C7, 6
	loop 0, music_surface_set7_52B
	loop_set 0, 2
music_surface_set7_552:
	call music_surface_set7_5D9
	call music_surface_set7_5D9
	call music_surface_set7_5D9
	note C7, 3
	note C7, 6
	note C7, 3
	note C7, 3
	note C7, 3
	note C7, 3
	note C7, 3
	call music_surface_set7_5D9
	call music_surface_set7_5D9
	call music_surface_set7_5D9
	note C7, 3
	note C7, 3
	instrument 13
	volume 108, 108
	note C7, 3
	note C7, 3
	instrument 5
	volume 96, 96
	note C7, 3
	note C7, 3
	instrument 13
	volume 108, 108
	note C7, 3
	note C7, 3
	loop 0, music_surface_set7_552
	loop 1, music_surface_set7_528
	loop_set 1, 2
music_surface_set7_59C:
	loop_set 0, 7
music_surface_set7_59F:
	instrument 18
	volume 32, 32
	note C7, 6
	note C7, 6
	instrument 5
	volume 96, 96
	note C7, 6
	instrument 18
	volume 32, 32
	note C7, 6
	loop 0, music_surface_set7_59F
	instrument 5
	volume 96, 96
	note C7, 6
	note C7, 3
	note C7, 3
	instrument 13
	volume 108, 108
	note C7, 3
	note C7, 3
	note C7, 3
	note C7, 3
	loop 1, music_surface_set7_59C
	jump music_surface_set7_525
music_surface_set7_5D9:
	instrument 18
	volume 32, 32
	note C7, 6
	volume 16, 16
	note C7, 3
	note C7, 3
	instrument 5
	volume 96, 96
	note C7, 6
	note C7, 6
	ret
music_surface_set7_5F1:
	instrument 18
	volume 32, 32
	note C7, 3
	volume 16, 16
	note C7, 3
	note C7, 3
	note C7, 3
	instrument 5
	volume 96, 96
	note C7, 6
	instrument 18
	volume 32, 32
	note C7, 3
	volume 16, 16
	note C7, 3
	ret
music_surface_set7_end:
