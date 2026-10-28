; music_title (song $0C)  ROM $08:B5D1, 1987 bytes. set 0 slot $02: title screen
music_title:
	.word music_title_end - music_title_hdr
music_title_hdr:
	.word music_title_010 - music_title_hdr	; track 0 (voice 0)
	.word music_title_12E - music_title_hdr	; track 1 (voice 1)
	.word music_title_232 - music_title_hdr	; track 2 (voice 2)
	.word music_title_2B8 - music_title_hdr	; track 3 (voice 3)
	.word music_title_354 - music_title_hdr	; track 4 (voice 4)
	.word music_title_461 - music_title_hdr	; track 5 (voice 5)
	.word music_title_58E - music_title_hdr	; track 6 (voice 6)
	.word music_title_6A5 - music_title_hdr	; track 7 (voice 7)
music_title_010:
	player_vol 112
	tempo 78
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -12
	fine_tune 210
	volume 0, 0
	vol_slide 192, 120, 24
	loop_set 0, 6
music_title_028:
	call music_title_0E5
	loop 0, music_title_028
	call music_title_0D4
	call music_title_0D4
	call music_title_0E5
	call music_title_0E5
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	call music_title_0D4
	call music_title_0D4
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	instrument 17
	transpose 2
	fine_tune 215
	transpose 2
	vol_env 2
	volume 16, 16
	vol_slide 48, 111, 111
	note G8, 48
	player_vol 160
	tempo 98
	instrument 1
	transpose -1
	pitch_env 2
	volume 127, 127
	fine_tune 175
	vol_env 4
	call music_title_0CD
	call music_title_107
	call music_title_121
	call music_title_0CD
	call music_title_121
	call music_title_114
	call music_title_0CD
	call music_title_107
	call music_title_121
	call music_title_0CD
	tempo 90
	player_vol 160
	note G7, 12
	note G6, 12
	note B6, 6
	note A6, 6
	note B6, 6
	note D7, 6
	tempo 82
	player_vol 128
	call music_title_114
	call music_title_121
	tempo 78
	player_vol 112
	call music_title_114
	call music_title_121
	vol_env 2
	player_vol 80
	volume 127, 127
	vol_slide 48, 16, 16
	note C6, 48
	end
music_title_0CD:
	call music_title_107
	call music_title_114
	ret
music_title_0D4:
	note F5, 6
	note C6, 6
	note F6, 6
	note A6, 6
	note F7, 6
	note C7, 6
	note A6, 6
	note F6, 6
	ret
music_title_0E5:
	note C6, 6
	note E6, 6
	note G6, 6
	note C7, 6
	note E7, 6
	note C7, 6
	note G6, 6
	note E6, 6
	ret
music_title_0F6:
	note G5, 6
	note B5, 6
	note D6, 6
	note G6, 6
	note G7, 6
	note B6, 6
	note G6, 6
	note D6, 6
	ret
music_title_107:
	note F7, 12
	note F6, 12
	note C7, 6
	note F6, 6
	note G6, 6
	note A6, 6
	ret
music_title_114:
	note C7, 12
	note G6, 12
	note C7, 6
	note G6, 6
	note A6, 6
	note B6, 6
	ret
music_title_121:
	note G7, 12
	note G6, 12
	note B6, 6
	note A6, 6
	note B6, 6
	note D7, 6
	ret
music_title_12E:
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -12
	fine_tune 210
	rest 2
	volume 0, 0
	vol_slide 192, 56, 56
	loop_set 0, 6
music_title_144:
	call music_title_0E5
	loop 0, music_title_144
	call music_title_0D4
	call music_title_0D4
	call music_title_0E5
	call music_title_0E5
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	call music_title_0D4
	call music_title_0D4
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	instrument 17
	transpose 2
	fine_tune 215
	transpose 2
	vol_env 2
	volume 16, 16
	vol_slide 48, 111, 111
	note G7, 46
	instrument 8
	pitch_env 2
	fine_tune 205
	volume 127, 111
	transpose -10
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	volume 127, 95
	transpose -5
	vol_env 2
	call music_title_210
	call music_title_21F
	end
music_title_1B9:
	vol_env 8
	note F8, 6
	note F8, 3
	note F8, 3
	vol_env 4
	note F8, 18
	vol_env 8
	note F8, 6
	note E8, 6
	note D8, 6
	note C8, 6
	note C8, 3
	note C8, 3
	vol_env 11
	note C8, 36
	ret
music_title_1D8:
	vol_env 8
	note F8, 6
	note F8, 3
	note F8, 3
	vol_env 4
	note F8, 18
	vol_env 8
	note F8, 6
	note E8, 6
	note D8, 6
	note G8, 6
	note G8, 3
	note G8, 3
	vol_env 11
	note G8, 36
	ret
music_title_1F7:
	vol_env 8
	note G8, 6
	note G8, 3
	note G8, 3
	vol_env 4
	note G8, 18
	vol_env 8
	note F8, 6
	note E8, 6
	note D8, 6
	vol_env 11
	note C8, 48
	ret
music_title_210:
	vol_env 2
	note F8, 36
	note E8, 6
	note D8, 6
	vol_slide 48, 8, 8
	note C8, 48
	ret
music_title_21F:
	volume 88, 88
	vol_slide 48, 16, 16
	note G8, 48
	volume 88, 88
	vol_slide 48, 16, 16
	note C8, 48
	ret
music_title_232:
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -12
	fine_tune 210
	rest 4
	volume 0, 0
	vol_slide 192, 0, 80
	loop_set 0, 6
music_title_248:
	call music_title_0E5
	loop 0, music_title_248
	call music_title_0D4
	call music_title_0D4
	call music_title_0E5
	call music_title_0E5
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	call music_title_0D4
	call music_title_0D4
	call music_title_0F6
	call music_title_0F6
	call music_title_0E5
	call music_title_0E5
	instrument 17
	transpose 2
	fine_tune 215
	transpose 2
	vol_env 2
	volume 32, 32
	vol_slide 48, 103, 103
	note C8, 44
	instrument 8
	transpose -13
	pitch_env 2
	volume 111, 111
	fine_tune 205
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	transpose -10
	call music_title_210
	call music_title_21F
	end
music_title_2B8:
	call music_title_2F6
	vol_slide 48, 127, 127
	note E7, 48
	instrument 9
	transpose -6
	pitch_env 2
	volume 76, 108
	fine_tune 255
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	call music_title_1B9
	call music_title_1D8
	call music_title_1B9
	call music_title_1F7
	instrument 17
	transpose 2
	fine_tune 215
	volume 64, 96
	transpose -10
	call music_title_210
	call music_title_21F
	end
music_title_2F6:
	instrument 17
	transpose 2
	fine_tune 215
	transpose 2
	pitch_env 2
	vol_env 2
	volume 0, 0
	vol_slide 192, 120, 88
	note C7, 192
	volume 72, 120
	vol_slide 96, 0, 32
	note C7, 96
	volume 120, 72
	vol_slide 96, 32, 0
	note F6, 96
	volume 72, 120
	vol_slide 96, 0, 32
	note C7, 96
	volume 120, 72
	vol_slide 96, 32, 0
	note G6, 96
	volume 72, 120
	vol_slide 96, 0, 32
	note C7, 96
	volume 120, 72
	vol_slide 96, 32, 0
	note F6, 96
	volume 72, 120
	vol_slide 96, 0, 32
	note G6, 96
	volume 120, 72
	vol_slide 96, 32, 0
	note C7, 96
	ret
music_title_354:
	instrument 17
	transpose 2
	fine_tune 215
	pitch_env 2
	vol_env 2
	rest 2
	volume 0, 0
	vol_slide 190, 96, 96
	note E7, 190
	loop_set 1, 8
music_title_36C:
	volume 120, 55
	vol_slide 48, 8, 8
	instrument 4
	note C6, 18
	loop_set 0, 5
music_title_37A:
	note C6, 6
	loop 0, music_title_37A
	volume 7, 120
	vol_slide 48, 8, 8
	instrument 3
	note D6, 18
	note D6, 6
	note D6, 6
	note D6, 6
	note D6, 6
	note D6, 6
	loop 1, music_title_36C
	instrument 4
	volume 64, 64
	vol_slide 48, 127, 127
	note A7, 2
	note A7, 2
	note A7, 2
	note A7, 2
	note A7, 2
	note A7, 2
	note F7, 2
	note F7, 2
	note F7, 2
	note F7, 2
	note F7, 2
	note F7, 2
	note C7, 2
	note C7, 2
	note C7, 2
	note C7, 2
	note C7, 2
	note C7, 2
	note A6, 2
	note A6, 2
	note A6, 2
	note A6, 2
	note A6, 2
	note A6, 2
	instrument 17
	transpose 2
	volume 104, 104
	fine_tune 215
	loop_set 0, 2
music_title_3DE:
	call music_title_442
	vol_env 4
	note F7, 3
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note F8, 3
	note G8, 3
	note A8, 3
	note B8, 3
	note C9, 3
	note D9, 3
	note E9, 3
	note F9, 3
	note Fs9, 3
	vol_env 11
	note G8, 48
	call music_title_442
	call music_title_41B
	volume 120, 120
	loop 0, music_title_3DE
	call music_title_41B
	call music_title_41B
	end
music_title_41B:
	vol_env 4
	note G7, 3
	note A7, 3
	note B7, 3
	note C8, 3
	note D8, 3
	note E8, 3
	note F8, 3
	note G8, 3
	note A8, 3
	note B8, 3
	note C9, 3
	note D9, 3
	note E9, 3
	note D9, 3
	note C9, 3
	note B8, 3
	vol_env 11
	note C8, 48
	ret
music_title_442:
	vol_env 8
	note A7, 6
	note A7, 3
	note A7, 3
	vol_env 4
	note A7, 18
	vol_env 8
	note A7, 6
	note B7, 6
	note A7, 6
	note C8, 6
	note C8, 3
	note C8, 3
	vol_env 11
	note G7, 36
	ret
music_title_461:
	instrument 0
	transpose -1
	pitch_env 2
	fine_tune 210
	vol_env 2
	volume 0, 0
	vol_slide 192, 119, 119
	note E7, 192
	vol_env 11
	note E7, 18
	note C7, 30
	note E7, 18
	note C7, 48
	note G6, 6
	note A6, 6
	note B6, 6
	note C7, 6
	note E7, 6
	note F7, 48
	note E7, 18
	note C7, 30
	note E7, 18
	note C7, 6
	note D7, 6
	note C7, 6
	note B6, 6
	note D7, 6
	note C7, 36
	note C7, 3
	note D7, 3
	note E7, 3
	note F7, 3
	note G7, 48
	note E7, 18
	note C7, 30
	note E7, 18
	note C7, 48
	note G6, 6
	note A6, 6
	note B6, 6
	note C7, 6
	note E7, 6
	note F7, 48
	note G7, 18
	note G6, 30
	note G7, 18
	note G6, 18
	note E7, 3
	note D7, 3
	note C7, 3
	note B6, 3
	note C7, 6
	note E7, 6
	note C7, 6
	note G7, 6
	note C7, 6
	note A7, 6
	note C7, 6
	note B7, 6
	note C8, 48
	note C7, 12
	note E7, 12
	note G7, 12
	note C8, 12
	instrument 0
	transpose -1
	vol_env 2
	pitch_env 2
	fine_tune 210
	call music_title_545
	instrument 8
	transpose 7
	pitch_env 2
	fine_tune 205
	vol_env 1
	volume 80, 112
	call music_title_684
	volume 72, 120
	call music_title_663
	volume 80, 112
	call music_title_684
	volume 88, 104
	call music_title_642
	volume 96, 96
	call music_title_684
	volume 104, 88
	call music_title_663
	volume 112, 80
	call music_title_642
	volume 120, 72
	call music_title_663
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -24
	fine_tune 210
	volume 80, 80
	call music_title_642
	call music_title_663
	call music_title_642
	call music_title_663
	end
music_title_545:
	volume 32, 32
	vol_slide 48, 104, 104
	note F8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note C8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note F8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note G8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note F8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note C8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note G8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note C8, 48
	ret
music_title_58E:
	instrument 0
	transpose -1
	pitch_env 2
	fine_tune 210
	vol_env 2
	volume 0, 0
	vol_slide 192, 127, 127
	note G6, 192
	vol_env 11
	note C7, 18
	note G6, 30
	note C7, 18
	note G6, 30
	note F6, 12
	note E6, 12
	note D6, 12
	note C6, 12
	note B6, 24
	note G6, 24
	note C7, 18
	note G6, 30
	note C7, 18
	note G6, 30
	note D7, 24
	note G7, 24
	note B7, 24
	note G7, 24
	note C7, 18
	note G6, 30
	note C7, 18
	note G6, 30
	note F7, 18
	note C7, 30
	note F7, 18
	note C7, 30
	note B7, 18
	note G7, 30
	note B7, 18
	note G7, 30
	note C7, 18
	note G6, 18
	note E6, 12
	note C6, 48
	note C7, 12
	note C7, 12
	note C7, 12
	note C7, 12
	instrument 16
	vol_env 2
	pitch_env 0
	transpose -24
	fine_tune 210
	loop_set 0, 2
music_title_5FC:
	volume 120, 88
	call music_title_684
	volume 112, 96
	call music_title_663
	volume 104, 104
	call music_title_684
	volume 96, 112
	call music_title_642
	volume 88, 120
	call music_title_684
	volume 96, 112
	call music_title_663
	volume 104, 104
	call music_title_642
	volume 112, 96
	call music_title_663
	loop 0, music_title_5FC
	volume 104, 104
	transpose -36
	call music_title_642
	call music_title_663
	call music_title_642
	call music_title_663
	end
music_title_642:
	note G7, 3
	note B7, 3
	note D8, 3
	note G8, 3
	note B8, 3
	note G9, 3
	note B8, 3
	note G8, 3
	note G9, 3
	note D9, 3
	note B8, 3
	note G8, 3
	note D8, 3
	note B7, 3
	note G7, 3
	note G6, 3
	ret
music_title_663:
	note C7, 3
	note E7, 3
	note G7, 3
	note C8, 3
	note E8, 3
	note C8, 3
	note G8, 3
	note C9, 3
	note C9, 3
	note G8, 3
	note C8, 3
	note E8, 3
	note C8, 3
	note G7, 3
	note E7, 3
	note C7, 3
	ret
music_title_684:
	note F6, 3
	note C7, 3
	note F7, 3
	note A7, 3
	note F8, 3
	note C8, 3
	note A7, 3
	note F7, 3
	note F7, 3
	note A7, 3
	note C8, 3
	note F8, 3
	note A7, 3
	note F7, 3
	note C7, 3
	note F6, 3
	ret
music_title_6A5:
	instrument 8
	pitch_env 2
	fine_tune 205
	transpose -5
	vol_env 1
	volume 0, 0
	vol_slide 192, 72, 72
	loop_set 0, 12
music_title_6B9:
	note E8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	loop 0, music_title_6B9
	loop_set 0, 4
music_title_6CC:
	note F8, 4
	note C8, 4
	note A7, 4
	note F7, 4
	note A8, 4
	note F8, 4
	loop 0, music_title_6CC
	loop_set 0, 4
music_title_6DF:
	note E8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	loop 0, music_title_6DF
	loop_set 0, 4
music_title_6F2:
	note G8, 4
	note D8, 4
	note B7, 4
	note G7, 4
	note B8, 4
	note G8, 4
	loop 0, music_title_6F2
	loop_set 0, 4
music_title_705:
	note E8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	note G8, 4
	note C8, 4
	loop 0, music_title_705
	loop_set 0, 4
music_title_718:
	note F8, 4
	note C8, 4
	note A7, 4
	note F7, 4
	note A8, 4
	note F8, 4
	loop 0, music_title_718
	loop_set 0, 8
music_title_72B:
	note G8, 2
	note D8, 2
	note B7, 2
	note G7, 2
	note B8, 2
	note G8, 2
	loop 0, music_title_72B
	volume 92, 92
	loop_set 0, 8
music_title_741:
	note E8, 2
	note C8, 2
	note G8, 2
	note C8, 2
	note G8, 2
	note C8, 2
	loop 0, music_title_741
	volume 32, 32
	vol_slide 24, 127, 127
	transpose -5
	loop_set 0, 4
music_title_75D:
	note E9, 2
	note C9, 2
	note G8, 2
	note C9, 2
	note G8, 2
	note C8, 2
	loop 0, music_title_75D
	instrument 17
	transpose 2
	volume 96, 96
	fine_tune 215
	vol_env 2
	call music_title_545
	volume 103, 103
	note F7, 24
	note D7, 24
	note E7, 24
	note C7, 24
	note F7, 24
	note D7, 24
	note G7, 12
	note C7, 12
	note B6, 12
	note G6, 12
	note F7, 24
	note D7, 24
	note E7, 24
	note C7, 24
	note G7, 24
	note D7, 24
	note C7, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note G8, 48
	volume 32, 32
	vol_slide 48, 104, 104
	note C8, 48
	volume 104, 104
	vol_slide 48, 16, 16
	note G7, 48
	volume 104, 104
	vol_env 11
	note C7, 48
	end
music_title_end:
