; music_surface_set5 (song $11)  ROM $08:CAD7, 978 bytes. slot $16 of set 5 (not heard)
music_surface_set5:
	.word music_surface_set5_end - music_surface_set5_hdr
music_surface_set5_hdr:
	.word music_surface_set5_010 - music_surface_set5_hdr	; track 0 (voice 0)
	.word music_surface_set5_0D7 - music_surface_set5_hdr	; track 1 (voice 1)
	.word music_surface_set5_1BA - music_surface_set5_hdr	; track 2 (voice 2)
	.word music_surface_set5_26F - music_surface_set5_hdr	; track 3 (voice 3)
	.word music_surface_set5_325 - music_surface_set5_hdr	; track 4 (voice 4)
	.word music_surface_set5_336 - music_surface_set5_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_surface_set5_010:
	tempo 100
	player_vol 96
	vol_env 8
	pitch_env 0
music_surface_set5_018:
	instrument 7
	transpose 2
	volume 72, 72
	fine_tune 215
	loop_set 0, 2
music_surface_set5_024:
	call music_surface_set5_0AA
	note G8, 8
	note G8, 4
	note C9, 12
	note D8, 4
	note C9, 4
	note B8, 4
	note A8, 4
	note B8, 4
	note A8, 4
	note G8, 24
	call music_surface_set5_0AA
	note G8, 4
	note E8, 4
	note D8, 4
	note C8, 12
	note G8, 4
	note B8, 4
	note C9, 4
	note D9, 4
	note E9, 4
	note D9, 4
	note C9, 24
	loop 0, music_surface_set5_024
	instrument 23
	transpose -18
	vol_env 1
	pitch_env 0
	volume 103, 103
	fine_tune 255
	loop_set 0, 2
music_surface_set5_068:
	call music_surface_set5_093
	note A8, 4
	note D9, 4
	note C9, 4
	note B8, 4
	note A8, 4
	note B8, 4
	note G8, 12
	note G9, 12
	call music_surface_set5_093
	note F9, 4
	note E9, 4
	note D9, 4
	note C9, 4
	note B8, 4
	note D9, 4
	note C9, 24
	loop 0, music_surface_set5_068
	jump music_surface_set5_018
music_surface_set5_093:
	note F9, 4
	note E9, 4
	note D9, 4
	note E9, 4
	note F9, 4
	note Fs9, 4
	note G9, 4
	note E9, 4
	note D9, 4
	note C9, 8
	note G8, 4
	ret
music_surface_set5_0AA:
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note C8, 4
	note C9, 8
	note B8, 4
	note A8, 8
	note G8, 4
	note A8, 4
	note G8, 4
	note Fs8, 4
	note F8, 4
	note Fs8, 4
	note A8, 4
	note G8, 24
	note D8, 4
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 4
	note A8, 4
	ret
music_surface_set5_0D7:
	instrument 24
	transpose -5
	vol_env 1
	pitch_env 0
	volume 96, 96
	fine_tune 205
music_surface_set5_0E4:
	call music_surface_set5_0EA
	jump music_surface_set5_0E4
music_surface_set5_0EA:
	loop_set 0, 2
music_surface_set5_0ED:
	call music_surface_set5_171
	note G6, 4
	note G6, 4
	note G6, 4
	note B6, 4
	note B6, 4
	note B6, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note D7, 4
	note D7, 4
	note D7, 4
	call music_surface_set5_171
	note C7, 4
	note C7, 4
	note C7, 4
	note G6, 4
	note G6, 4
	note G6, 4
	note E7, 4
	note E7, 4
	note E7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	loop 0, music_surface_set5_0ED
	vol_env 8
	loop_set 0, 2
music_surface_set5_12C:
	note F6, 8
	note F6, 4
	note A6, 8
	note A6, 4
	note B6, 8
	note B6, 4
	note C7, 8
	note C7, 4
	note D7, 8
	note D7, 4
	note E7, 8
	note E7, 4
	note F7, 8
	note F7, 4
	note G7, 8
	note G7, 4
	note F6, 8
	note F6, 4
	note A6, 8
	note A6, 4
	note B6, 8
	note B6, 4
	note C7, 8
	note C7, 4
	note G6, 8
	note G6, 4
	note B6, 8
	note B6, 4
	note D7, 8
	note D7, 4
	note C7, 8
	note C7, 4
	loop 0, music_surface_set5_12C
	ret
music_surface_set5_171:
	note C7, 4
	note C7, 4
	note C7, 4
	note E7, 4
	note E7, 4
	note E7, 4
	note G7, 4
	note G7, 4
	note G7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note D7, 4
	note D7, 4
	note D7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note B6, 4
	note B6, 4
	note B6, 4
	note G6, 4
	note G6, 4
	note G6, 4
	note D7, 4
	note D7, 4
	note D7, 4
	note A6, 4
	note A6, 4
	note A6, 4
	note F7, 4
	note F7, 4
	note F7, 4
	note D7, 4
	note D7, 4
	note D7, 4
	ret
music_surface_set5_1BA:
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -2
music_surface_set5_1C4:
	volume 127, 127
	loop_set 0, 2
music_surface_set5_1CA:
	call music_surface_set5_25A
	rest 8
	note D8, 4
	note D8, 12
	note A8, 12
	note A8, 12
	rest 8
	note G8, 4
	note Fs8, 8
	note E8, 4
	note D8, 12
	note D8, 12
	call music_surface_set5_25A
	rest 8
	note D8, 4
	note D8, 12
	note A8, 12
	note D8, 12
	note E8, 8
	note Fs8, 4
	note G8, 8
	note A8, 4
	note C9, 12
	note C9, 12
	loop 0, music_surface_set5_1CA
	volume 96, 96
	loop_set 0, 2
music_surface_set5_206:
	call music_surface_set5_241
	vol_env 1
	note E9, 4
	note E9, 4
	note E9, 4
	note F9, 4
	note F9, 4
	note Fs9, 4
	note G9, 4
	note G9, 4
	note G9, 4
	note G9, 4
	note G9, 4
	note G9, 4
	call music_surface_set5_241
	vol_env 1
	note G9, 4
	note G9, 4
	note G9, 4
	note A9, 4
	note A9, 4
	note B9, 4
	vol_env 8
	note C10, 12
	note C10, 12
	loop 0, music_surface_set5_206
	jump music_surface_set5_1C4
music_surface_set5_241:
	vol_env 1
	note F9, 4
	note F9, 4
	note F9, 4
	vol_env 8
	note F9, 12
	vol_env 1
	note F9, 4
	note F9, 4
	note F9, 4
	vol_env 8
	note F9, 12
	ret
music_surface_set5_25A:
	rest 8
	note C8, 4
	note C8, 12
	note E8, 12
	note C8, 12
	rest 8
	note D8, 4
	note G7, 12
	note B7, 12
	note G7, 12
	ret
music_surface_set5_26F:
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -2
music_surface_set5_279:
	volume 127, 127
	loop_set 0, 2
music_surface_set5_27F:
	call music_surface_set5_310
	rest 8
	note A7, 4
	note A7, 12
	note E8, 12
	note E8, 12
	rest 8
	note D8, 4
	note Cs8, 8
	note B7, 4
	note A7, 12
	note A7, 12
	call music_surface_set5_310
	rest 8
	note A7, 4
	note A7, 12
	note E8, 12
	note A7, 12
	note B7, 8
	note Cs8, 4
	note D8, 8
	note E8, 4
	note G8, 12
	note G8, 12
	loop 0, music_surface_set5_27F
	volume 96, 96
	loop_set 0, 2
music_surface_set5_2BB:
	call music_surface_set5_2F7
	vol_env 1
	note B8, 4
	note B8, 4
	note B8, 4
	note C9, 4
	note C9, 4
	note Cs9, 4
	note D9, 4
	note D9, 4
	note D9, 4
	note D9, 4
	note D9, 4
	note D9, 4
	call music_surface_set5_2F7
	vol_env 1
	note D9, 4
	note D9, 4
	note D9, 4
	note E9, 4
	note E9, 4
	note Fs9, 4
	vol_env 8
	note G9, 12
	note G9, 12
	loop 0, music_surface_set5_2BB
	jump music_surface_set5_279
	.byte $89	; unreachable
music_surface_set5_2F7:
	vol_env 1
	note C9, 4
	note C9, 4
	note C9, 4
	vol_env 8
	note C9, 12
	vol_env 1
	note C9, 4
	note C9, 4
	note C9, 4
	vol_env 8
	note C9, 12
	ret
music_surface_set5_310:
	rest 8
	note G7, 4
	note G7, 12
	note C8, 12
	note G7, 12
	rest 8
	note A7, 4
	note D7, 12
	note G7, 12
	note D7, 12
	ret
music_surface_set5_325:
	instrument 7
	transpose 2
	volume 64, 64
	fine_tune 215
	vol_env 1
music_surface_set5_330:
	call music_surface_set5_0EA
	jump music_surface_set5_330
music_surface_set5_336:
	pitch_env 0
	fine_tune 125
	vol_env 1
	transpose 0
music_surface_set5_33E:
	loop_set 1, 2
music_surface_set5_341:
	call music_surface_set5_3A9
	instrument 6
	volume 72, 72
	note A7, 4
	note A7, 4
	note F7, 4
	note F7, 8
	note C7, 4
	call music_surface_set5_3A9
	instrument 5
	volume 72, 72
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	loop 1, music_surface_set5_341
	loop_set 1, 4
music_surface_set5_36E:
	loop_set 0, 2
music_surface_set5_371:
	instrument 5
	volume 72, 72
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 8
	note C7, 4
	loop 0, music_surface_set5_371
	loop_set 0, 2
music_surface_set5_387:
	instrument 18
	volume 24, 24
	note C7, 8
	note C7, 4
	instrument 5
	volume 72, 72
	note C7, 8
	volume 24, 24
	instrument 18
	note C7, 4
	loop 0, music_surface_set5_387
	loop 1, music_surface_set5_36E
	jump music_surface_set5_33E
music_surface_set5_3A9:
	loop_set 0, 7
music_surface_set5_3AC:
	instrument 18
	volume 32, 32
	note C7, 4
	volume 16, 16
	note C7, 4
	note C7, 4
	instrument 5
	volume 80, 80
	note C7, 4
	instrument 18
	volume 32, 32
	note C7, 4
	volume 8, 8
	note C7, 4
	loop 0, music_surface_set5_3AC
	ret
music_surface_set5_end:
