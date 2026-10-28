; music_game_start (song $0B)  ROM $08:C256, 264 bytes. set 0 slot $04: plays when a game is started, before the game sound set loads
music_game_start:
	.word music_game_start_end - music_game_start_hdr
music_game_start_hdr:
	.word music_game_start_010 - music_game_start_hdr	; track 0 (voice 0)
	.word music_game_start_033 - music_game_start_hdr	; track 1 (voice 1)
	.word music_game_start_05C - music_game_start_hdr	; track 2 (voice 2)
	.word music_game_start_094 - music_game_start_hdr	; track 3 (voice 3)
	.word music_game_start_0B7 - music_game_start_hdr	; track 4 (voice 4)
	.word music_game_start_0C4 - music_game_start_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_game_start_010:
	tempo 80
	player_vol 144
	instrument 17
	transpose -1
	vol_env 4
	pitch_env 0
	volume 96, 96
	fine_tune 175
	loop_set 0, 4
music_game_start_024:
	note G6, 6
	note G6, 6
	rest 36
	loop 0, music_game_start_024
	vol_env 11
	note G6, 48
	end
music_game_start_033:
	transpose -1
	call music_game_start_040
	call music_game_start_040
	vol_env 11
	note C7, 48
	end
music_game_start_040:
	instrument 0
	vol_env 2
	pitch_env 0
	fine_tune 210
	volume 127, 127
	note G6, 12
	note Gs6, 12
	note F6, 12
	note C6, 12
	note B6, 12
	note Gs6, 12
	note G6, 12
	note D6, 12
	ret
music_game_start_05C:
	instrument 18
	vol_env 2
	transpose 12
	loop_set 0, 14
music_game_start_065:
	volume 42, 42
	note C7, 3
	volume 24, 24
	note C7, 3
	note C7, 3
	note C7, 3
	loop 0, music_game_start_065
	volume 42, 42
	vol_slide 24, 0, 0
	loop_set 0, 8
music_game_start_081:
	note C7, 3
	loop 0, music_game_start_081
	transpose 0
	vol_env 4
	instrument 3
	volume 127, 127
	note F4, 48
	end
	.byte $89	; unreachable
music_game_start_094:
	transpose 0
	pitch_env 0
	fine_tune 175
	vol_env 4
	loop_set 0, 8
music_game_start_09F:
	volume 120, 72
	instrument 2
	note A6, 12
	volume 72, 120
	instrument 3
	note A6, 12
	loop 0, music_game_start_09F
	volume 127, 127
	note A5, 48
	end
music_game_start_0B7:
	transpose -6
	call music_game_start_040
	call music_game_start_040
	vol_env 11
	note G6, 48
	end
music_game_start_0C4:
	instrument 14
	pitch_env 0
	fine_tune 125
	vol_env 2
	transpose -2
	loop_set 1, 4
music_game_start_0D1:
	volume 24, 24
	vol_slide 24, 96, 96
	loop_set 0, 4
music_game_start_0DB:
	call music_game_start_103
	loop 0, music_game_start_0DB
	volume 104, 104
	vol_slide 24, 16, 16
	loop_set 0, 4
music_game_start_0EC:
	call music_game_start_103
	loop 0, music_game_start_0EC
	loop 1, music_game_start_0D1
	transpose 0
	vol_env 4
	instrument 3
	volume 127, 127
	note A4, 48
	end
music_game_start_103:
	note Gs8, 3
	note G8, 3
	ret
music_game_start_end:
