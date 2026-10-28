; music_surface_set6 (song $12)  ROM $08:C71D, 952 bytes. slot $16 of set 6: surface (scenario run b3)
music_surface_set6:
	.word music_surface_set6_end - music_surface_set6_hdr
music_surface_set6_hdr:
	.word music_surface_set6_08E - music_surface_set6_hdr	; track 0 (voice 0)
	.word music_surface_set6_131 - music_surface_set6_hdr	; track 1 (voice 1)
	.word music_surface_set6_200 - music_surface_set6_hdr	; track 2 (voice 2)
	.word music_surface_set6_211 - music_surface_set6_hdr	; track 3 (voice 3)
	.word music_surface_set6_2E5 - music_surface_set6_hdr	; track 4 (voice 4)
	.word music_surface_set6_2F3 - music_surface_set6_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set6_010 - music_surface_set6_hdr	; track 7 (voice 7)
music_surface_set6_010:
	volume 127, 127
	vol_env 2
	rest 120
music_surface_set6_017:
	transpose 0
	instrument 0
	note A6, 10
	note A6, 10
	rest 20
	note A6, 10
	note A6, 10
	note A6, 10
	rest 120
	instrument 25
	transpose 0
	note E7, 5
	transpose 1
	note E7, 5
	transpose 2
	note E7, 5
	note E7, 5
	note E7, 5
	rest 20
	instrument 0
	transpose 2
	note A6, 10
	note A6, 10
	note A6, 10
	note A6, 10
	note A6, 10
	note A6, 10
	note A6, 10
	rest 20
	note A6, 10
	note A6, 10
	rest 120
	instrument 25
	transpose 0
	note F7, 4
	transpose 1
	note F7, 4
	transpose 2
	note F7, 5
	note F7, 5
	rest 220
	transpose 0
	note E7, 4
	transpose 1
	note E7, 4
	transpose 2
	note E7, 5
	note E7, 5
	note E7, 5
	note E7, 5
	rest 40
	transpose 0
	note F7, 4
	transpose 1
	note F7, 4
	transpose 2
	note F7, 5
	note F7, 5
	jump music_surface_set6_017
music_surface_set6_08E:
	tempo 112
	player_vol 144
	instrument 24
	transpose -5
	pitch_env 0
	volume 127, 127
	fine_tune 205
	vol_env 8
music_surface_set6_09F:
	loop_set 0, 2
music_surface_set6_0A2:
	note C7, 12
	note E7, 12
	note G6, 12
	note B6, 12
	note C7, 12
	note E7, 12
	note G7, 12
	note C7, 12
	note G6, 12
	note B6, 12
	note D7, 12
	note G6, 12
	note C7, 12
	note D7, 12
	note E7, 12
	note C7, 12
	note B6, 12
	note A6, 12
	note G6, 12
	note E6, 12
	note B6, 12
	note A6, 12
	note E7, 12
	note C7, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note D6, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note D6, 12
	note C7, 12
	note B6, 12
	note A6, 12
	note G6, 12
	loop 0, music_surface_set6_0A2
	note C7, 12
	note E7, 12
	note G7, 12
	note C7, 12
	note G6, 12
	note B6, 12
	note D7, 12
	note G6, 12
	note D7, 12
	note E7, 12
	note F7, 12
	note Fs7, 12
	note G7, 12
	note E7, 12
	note C7, 12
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
	note E7, 12
	note F7, 12
	note Fs7, 12
	note G7, 12
	note C7, 12
	note B6, 12
	note C7, 12
	jump music_surface_set6_09F
music_surface_set6_131:
	instrument 14
	transpose 10
	pitch_env 0
	volume 96, 96
	fine_tune 125
music_surface_set6_13C:
	call music_surface_set6_142
	jump music_surface_set6_13C
music_surface_set6_142:
	call music_surface_set6_1B3
	note G8, 8
	note A8, 12
	note G8, 4
	note A8, 12
	note G8, 12
	call music_surface_set6_1B3
	note G8, 8
	note A8, 4
	vol_env 8
	note D8, 12
	note C8, 12
	note B7, 12
	vol_env 4
	note E8, 36
	note F8, 8
	note D8, 40
	vol_env 8
	note E8, 8
	note F8, 4
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note C8, 4
	note B7, 8
	note A7, 4
	note F8, 8
	note D8, 4
	note C8, 12
	note C8, 12
	note C8, 12
	note D8, 12
	vol_env 4
	note E8, 32
	vol_env 1
	note E8, 4
	vol_env 8
	note F8, 8
	vol_env 4
	note D8, 28
	note A8, 24
	vol_env 8
	note G8, 4
	note F8, 4
	note E8, 4
	note D8, 4
	note C8, 4
	note B7, 4
	note G7, 8
	note A7, 4
	note B7, 8
	note D8, 4
	vol_env 4
	note C8, 48
	ret
music_surface_set6_1B3:
	vol_env 8
	note C8, 12
	note E8, 8
	note G8, 4
	note Gs8, 8
	note A8, 4
	rest 8
	note G8, 16
	rest 36
	note D8, 12
	note E8, 8
	note C8, 4
	note A8, 8
	note D8, 4
	note F8, 8
	note A8, 4
	note B8, 12
	note As8, 12
	note A8, 12
	note Gs8, 12
	note G8, 24
	note D8, 8
	note E8, 4
	note Fs8, 8
	note D8, 4
	note G8, 24
	note C8, 24
	note D8, 12
	note E8, 12
	note F8, 12
	note Fs8, 12
	note G8, 8
	note A8, 12
	note G8, 4
	note A8, 8
	note G8, 4
	note A8, 8
	note G8, 4
	ret
music_surface_set6_200:
	instrument 7
	transpose -10
	pitch_env 0
	volume 96, 96
	fine_tune 215
music_surface_set6_20B:
	call music_surface_set6_142
	jump music_surface_set6_20B
music_surface_set6_211:
	instrument 23
	pitch_env 0
	fine_tune 255
	transpose -18
music_surface_set6_219:
	call music_surface_set6_21F
	jump music_surface_set6_219
music_surface_set6_21F:
	volume 0, 0
	loop_set 1, 2
music_surface_set6_225:
	vol_env 2
	note E8, 20
	vol_env 4
	note E8, 40
	volume 87, 87
	vol_env 8
	note G7, 4
	note A7, 4
	note C8, 4
	note D8, 8
	note E8, 12
	note E8, 4
	rest 24
	note F7, 4
	note D7, 4
	note E7, 4
	note A7, 4
	note D8, 4
	note C8, 4
	note C8, 8
	note G8, 4
	note D8, 8
	note A7, 4
	note F7, 8
	note A7, 4
	note G7, 8
	note E7, 16
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note D8, 12
	note G7, 16
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note G8, 4
	rest 8
	note G8, 16
	note E8, 8
	note F8, 4
	rest 8
	note Fs8, 4
	rest 8
	note G8, 4
	note G8, 12
	note E8, 8
	note F8, 4
	rest 8
	note Fs8, 4
	rest 8
	note G8, 4
	rest 8
	note A8, 4
	note C9, 12
	note C9, 12
	note B8, 12
	loop 1, music_surface_set6_225
	vol_env 2
	note G8, 12
	vol_env 4
	note G8, 36
	note A7, 24
	note F8, 24
	vol_env 8
	note B7, 8
	note C8, 4
	note B7, 4
	note C8, 4
	note Cs8, 4
	note D8, 8
	note G7, 4
	note G8, 12
	note C9, 12
	note C9, 12
	note C9, 12
	note B8, 12
	vol_env 2
	note G8, 12
	vol_env 4
	note G8, 36
	note A7, 24
	note F8, 24
	note G8, 24
	note D8, 24
	note C8, 12
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note C9, 4
	rest 8
	note C9, 4
	ret
music_surface_set6_2E5:
	instrument 24
	transpose -5
	pitch_env 0
	fine_tune 205
music_surface_set6_2ED:
	call music_surface_set6_21F
	jump music_surface_set6_2ED
music_surface_set6_2F3:
	pitch_env 0
	fine_tune 125
	vol_env 2
	transpose 0
music_surface_set6_2FB:
	loop_set 1, 2
music_surface_set6_2FE:
	loop_set 0, 4
music_surface_set6_301:
	instrument 18
	volume 32, 32
	note C7, 8
	note C7, 4
	instrument 5
	volume 96, 96
	note C7, 12
	instrument 18
	volume 32, 32
	note C7, 8
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 12
	instrument 18
	volume 32, 32
	note C7, 8
	note C7, 4
	instrument 5
	volume 96, 96
	note C7, 12
	instrument 18
	volume 32, 32
	note C7, 8
	note C7, 4
	instrument 5
	volume 96, 96
	note C7, 8
	note C7, 4
	loop 0, music_surface_set6_301
	note C7, 8
	note C7, 4
	instrument 6
	volume 96, 96
	note F7, 8
	note F7, 4
	note D7, 4
	note D7, 4
	note D7, 4
	note C7, 8
	note C7, 4
	loop 1, music_surface_set6_2FE
	call music_surface_set6_38E
	instrument 6
	volume 96, 96
	note F7, 8
	note F7, 4
	note D7, 8
	note D7, 4
	call music_surface_set6_38E
	instrument 6
	volume 96, 96
	note F7, 4
	note D7, 4
	note C7, 4
	instrument 5
	vol_env 2
	volume 96, 96
	note C7, 8
	note C7, 4
	jump music_surface_set6_2FB
music_surface_set6_38E:
	loop_set 0, 7
music_surface_set6_391:
	vol_env 1
	instrument 18
	volume 40, 40
	note C7, 4
	volume 24, 24
	note C7, 4
	note C7, 4
	instrument 5
	vol_env 2
	volume 96, 96
	note C7, 8
	vol_env 1
	instrument 18
	volume 32, 32
	note C7, 4
	loop 0, music_surface_set6_391
	ret
music_surface_set6_end:
