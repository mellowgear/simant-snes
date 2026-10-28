; music_surface_set10 (song $2E)  ROM $08:D400, 1026 bytes. slot $16 of set 10 (not heard)
music_surface_set10:
	.word music_surface_set10_end - music_surface_set10_hdr
music_surface_set10_hdr:
	.word music_surface_set10_010 - music_surface_set10_hdr	; track 0 (voice 0)
	.word music_surface_set10_0D3 - music_surface_set10_hdr	; track 1 (voice 1)
	.word music_surface_set10_18A - music_surface_set10_hdr	; track 2 (voice 2)
	.word music_surface_set10_23F - music_surface_set10_hdr	; track 3 (voice 3)
	.word music_surface_set10_2F5 - music_surface_set10_hdr	; track 4 (voice 4)
	.word music_surface_set10_36F - music_surface_set10_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_surface_set10_010:
	tempo 112
	player_vol 144
	vol_env 8
	pitch_env 0
music_surface_set10_018:
	instrument 28
	transpose -2
	volume 80, 80
	fine_tune 120
	loop_set 0, 2
music_surface_set10_024:
	call music_surface_set10_0A6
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
	call music_surface_set10_0A6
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
	loop 0, music_surface_set10_024
	instrument 7
	transpose 2
	volume 72, 72
	fine_tune 215
	loop_set 0, 2
music_surface_set10_064:
	call music_surface_set10_08F
	note A8, 4
	note D9, 4
	note C9, 4
	note B8, 4
	note A8, 4
	note B8, 4
	note G8, 12
	note G9, 12
	call music_surface_set10_08F
	note F9, 4
	note E9, 4
	note D9, 4
	note C9, 4
	note B8, 4
	note D9, 4
	note C9, 24
	loop 0, music_surface_set10_064
	jump music_surface_set10_018
music_surface_set10_08F:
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
music_surface_set10_0A6:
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
music_surface_set10_0D3:
	volume 127, 127
	instrument 17
	pitch_env 0
	fine_tune 175
	transpose -1
	vol_env 4
music_surface_set10_0E0:
	loop_set 0, 2
music_surface_set10_0E3:
	call music_surface_set10_159
	note G6, 8
	note G6, 4
	note B6, 8
	note B6, 4
	note C7, 8
	note C7, 4
	note D7, 8
	note D7, 4
	call music_surface_set10_159
	note C7, 8
	note C7, 4
	note G6, 8
	note G6, 4
	note E7, 8
	note E7, 4
	note C7, 8
	note C7, 4
	loop 0, music_surface_set10_0E3
	vol_env 8
	loop_set 0, 2
music_surface_set10_112:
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
	loop 0, music_surface_set10_112
	jump music_surface_set10_0E0
music_surface_set10_159:
	note C7, 8
	note C7, 4
	note E7, 8
	note E7, 4
	note G7, 8
	note G7, 4
	note C7, 8
	note C7, 4
	note D7, 8
	note D7, 4
	note C7, 8
	note C7, 4
	note B6, 8
	note B6, 4
	note G6, 8
	note G6, 4
	note D7, 8
	note D7, 4
	note A6, 8
	note A6, 4
	note F7, 8
	note F7, 4
	note D7, 8
	note D7, 4
	ret
music_surface_set10_18A:
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -2
music_surface_set10_194:
	volume 127, 127
	loop_set 0, 2
music_surface_set10_19A:
	call music_surface_set10_22A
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
	call music_surface_set10_22A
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
	loop 0, music_surface_set10_19A
	volume 96, 96
	loop_set 0, 2
music_surface_set10_1D6:
	call music_surface_set10_211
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
	call music_surface_set10_211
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
	loop 0, music_surface_set10_1D6
	jump music_surface_set10_194
music_surface_set10_211:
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
music_surface_set10_22A:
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
music_surface_set10_23F:
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 8
	transpose -2
music_surface_set10_249:
	volume 127, 127
	loop_set 0, 2
music_surface_set10_24F:
	call music_surface_set10_2E0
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
	call music_surface_set10_2E0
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
	loop 0, music_surface_set10_24F
	volume 96, 96
	loop_set 0, 2
music_surface_set10_28B:
	call music_surface_set10_2C7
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
	call music_surface_set10_2C7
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
	loop 0, music_surface_set10_28B
	jump music_surface_set10_249
	.byte $89	; unreachable
music_surface_set10_2C7:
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
music_surface_set10_2E0:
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
music_surface_set10_2F5:
	volume 96, 96
	instrument 7
	transpose 2
	volume 0, 0
	fine_tune 215
	loop_set 0, 2
music_surface_set10_304:
	vol_env 8
	note E8, 12
	note C8, 12
	note D8, 12
	note G7, 12
	note D7, 12
	note G6, 12
	note E8, 12
	note C8, 12
	note D8, 12
	note G7, 12
	note E8, 12
	note C8, 12
	note D8, 12
	note G7, 12
	note E8, 12
	note C8, 12
	vol_env 1
	note E8, 8
	note E8, 4
	note C8, 8
	note C8, 4
	note D8, 8
	note D8, 4
	note G7, 8
	note G7, 4
	note D7, 8
	note D7, 4
	note G6, 8
	note G6, 4
	note E8, 8
	note E8, 4
	note C8, 8
	note C8, 4
	note D8, 8
	note D8, 4
	note G7, 8
	note G7, 4
	note E8, 8
	note E8, 4
	note C8, 8
	note C8, 4
	note D8, 8
	note D8, 4
	note G7, 8
	note G7, 4
	note E8, 8
	note E8, 4
	note C8, 8
	note C8, 4
	loop 0, music_surface_set10_304
	rest 1
	end
music_surface_set10_36F:
	pitch_env 0
	fine_tune 125
	vol_env 1
	transpose 0
music_surface_set10_377:
	loop_set 1, 2
music_surface_set10_37A:
	call music_surface_set10_3E2
	instrument 6
	volume 72, 72
	note A7, 4
	note A7, 4
	note F7, 4
	note F7, 8
	note C7, 4
	call music_surface_set10_3E2
	instrument 5
	volume 72, 72
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 4
	loop 1, music_surface_set10_37A
	loop_set 1, 4
music_surface_set10_3A7:
	loop_set 0, 2
music_surface_set10_3AA:
	instrument 5
	volume 72, 72
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 8
	note C7, 4
	loop 0, music_surface_set10_3AA
	loop_set 0, 2
music_surface_set10_3C0:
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
	loop 0, music_surface_set10_3C0
	loop 1, music_surface_set10_3A7
	jump music_surface_set10_377
music_surface_set10_3E2:
	loop_set 0, 7
music_surface_set10_3E5:
	instrument 18
	volume 24, 24
	note C7, 8
	instrument 5
	volume 56, 56
	note C7, 4
	volume 72, 72
	note C7, 8
	volume 48, 48
	note C7, 4
	loop 0, music_surface_set10_3E5
	ret
music_surface_set10_end:
