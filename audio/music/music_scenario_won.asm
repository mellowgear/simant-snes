; music_scenario_won (song $03)  ROM $08:A52A, 295 bytes. slot $08 in game sets; heard on port 3 with "Congratulations. Save your game", and when returning to the main menu before set 0 reloads
music_scenario_won:
	.word music_scenario_won_end - music_scenario_won_hdr
music_scenario_won_hdr:
	.word music_scenario_won_010 - music_scenario_won_hdr	; track 0 (voice 0)
	.word music_scenario_won_05A - music_scenario_won_hdr	; track 1 (voice 1)
	.word music_scenario_won_079 - music_scenario_won_hdr	; track 2 (voice 2)
	.word music_scenario_won_0BF - music_scenario_won_hdr	; track 3 (voice 3)
	.word music_scenario_won_0EE - music_scenario_won_hdr	; track 4 (voice 4)
	.word music_scenario_won_0FF - music_scenario_won_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
music_scenario_won_010:
	tempo 120
	player_vol 176
	instrument 17
	transpose 11
	vol_env 1
	pitch_env 0
	volume 120, 120
	fine_tune 175
	note G5, 8
	note G5, 4
	note G5, 8
	note G5, 4
	note B5, 8
	note B5, 4
	note D6, 8
	note D6, 4
	note C6, 8
	note C6, 4
	note C6, 8
	note C6, 4
	note E6, 8
	note E6, 4
	note G6, 8
	note G6, 4
	note B5, 8
	note B5, 4
	note B5, 8
	note B5, 4
	note D6, 8
	note D6, 4
	note E6, 8
	note Fs6, 4
	note G5, 12
	note G6, 12
	note G5, 12
	note G6, 12
	end
music_scenario_won_05A:
	instrument 18
	vol_env 2
	transpose 12
	loop_set 0, 15
music_scenario_won_063:
	volume 26, 26
	note C7, 8
	volume 16, 16
	note C7, 4
	loop 0, music_scenario_won_063
	volume 26, 26
	note C7, 4
	rest 8
	end
music_scenario_won_079:
	instrument 7
	transpose 2
	pitch_env 0
	volume 64, 64
	fine_tune 215
	vol_env 1
	call music_scenario_won_08A
	end
music_scenario_won_08A:
	note G7, 12
	note G7, 8
	note D7, 4
	rest 8
	note G7, 4
	note A7, 8
	note B7, 4
	note A7, 12
	note A7, 8
	note E7, 4
	rest 8
	note A7, 4
	note B7, 8
	note C8, 4
	note B7, 8
	note A7, 4
	note G7, 8
	note Fs7, 4
	note G7, 12
	note A7, 12
	note G7, 12
	note D7, 4
	note E7, 4
	note Fs7, 4
	note G7, 12
	note G8, 12
	ret
music_scenario_won_0BF:
	transpose 0
	pitch_env 0
	fine_tune 175
	volume 80, 80
	loop_set 0, 7
music_scenario_won_0CB:
	vol_env 4
	instrument 13
	note A7, 8
	note D7, 4
	vol_env 9
	instrument 5
	note A6, 4
	instrument 13
	note C7, 4
	note F7, 4
	loop 0, music_scenario_won_0CB
	vol_env 9
	note A7, 4
	note A7, 4
	note A7, 4
	note A6, 12
	end
music_scenario_won_0EE:
	instrument 7
	transpose -3
	pitch_env 0
	volume 56, 56
	fine_tune 215
	vol_env 1
	call music_scenario_won_08A
	end
music_scenario_won_0FF:
	instrument 19
	vol_env 2
	pitch_env 0
	transpose 0
	fine_tune 210
	volume 80, 80
	note G8, 12
	note D8, 12
	note B7, 12
	note G7, 12
	note C8, 12
	note D8, 12
	note E8, 12
	note G8, 12
	note A7, 24
	note D8, 24
	note G8, 24
	note G7, 12
	note G8, 12
	end
music_scenario_won_end:
