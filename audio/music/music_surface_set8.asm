; music_surface_set8 (song $14)  ROM $08:CEAB, 1363 bytes. slot $16 of set 8: surface (scenario run b2)
music_surface_set8:
	.word music_surface_set8_end - music_surface_set8_hdr
music_surface_set8_hdr:
	.word music_surface_set8_071 - music_surface_set8_hdr	; track 0 (voice 0)
	.word music_surface_set8_12E - music_surface_set8_hdr	; track 1 (voice 1)
	.word music_surface_set8_25B - music_surface_set8_hdr	; track 2 (voice 2)
	.word music_surface_set8_374 - music_surface_set8_hdr	; track 3 (voice 3)
	.word music_surface_set8_3B6 - music_surface_set8_hdr	; track 4 (voice 4)
	.word music_surface_set8_427 - music_surface_set8_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word music_surface_set8_010 - music_surface_set8_hdr	; track 7 (voice 7)
music_surface_set8_010:
	vol_env 2
	rest 120
music_surface_set8_014:
	instrument 25
	volume 0, 0
	vol_slide 60, 80, 80
	loop_set 0, 10
music_surface_set8_020:
	call music_surface_set8_058
	loop 0, music_surface_set8_020
	vol_slide 120, 8, 8
	loop_set 0, 10
music_surface_set8_02E:
	call music_surface_set8_058
	loop 0, music_surface_set8_02E
	loop_set 0, 3
music_surface_set8_038:
	volume 127, 127
	instrument 24
	note F6, 16
	instrument 0
	note D7, 22
	rest 120
	instrument 24
	note G6, 16
	instrument 0
	note E7, 22
	rest 240
	loop 0, music_surface_set8_038
	rest 240
	jump music_surface_set8_014
music_surface_set8_058:
	note C7, 5
	note D7, 5
	note G7, 5
	note C7, 5
	note G7, 5
	note D7, 5
	note F7, 5
	note D7, 5
	note E7, 5
	note D7, 5
	note G7, 5
	note D7, 5
	ret
music_surface_set8_071:
	tempo 117
	player_vol 80
	instrument 7
	transpose 2
	pitch_env 0
	volume 96, 96
	fine_tune 215
	vol_env 4
music_surface_set8_082:
	loop_set 1, 2
music_surface_set8_085:
	loop_set 0, 2
music_surface_set8_088:
	note C7, 12
	note B6, 12
	note A6, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note G6, 12
	note C7, 12
	note D7, 12
	note C7, 12
	note B6, 12
	note A6, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note G6, 12
	call music_surface_set8_10D
	loop 0, music_surface_set8_088
	note F6, 12
	note G6, 12
	note A6, 12
	note F6, 12
	note C7, 12
	note D7, 12
	note E7, 12
	note C7, 12
	note E6, 12
	note F6, 12
	note Fs6, 12
	note G6, 12
	note A6, 12
	note Gs6, 8
	note G6, 28
	call music_surface_set8_10D
	loop 1, music_surface_set8_085
	loop_set 0, 2
music_surface_set8_0D7:
	call music_surface_set8_0F4
	note E7, 12
	note F7, 12
	note Fs7, 12
	note G7, 12
	call music_surface_set8_0F4
	note C7, 12
	note E7, 12
	note G7, 12
	note C7, 12
	loop 0, music_surface_set8_0D7
	jump music_surface_set8_082
music_surface_set8_0F4:
	note C7, 12
	note G6, 12
	note E7, 12
	note C7, 12
	note D6, 12
	note G6, 12
	note F6, 12
	note D6, 12
	note G6, 12
	note B6, 12
	note C7, 12
	note D7, 12
	ret
music_surface_set8_10D:
	note G6, 12
	note E6, 12
	note C7, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note C7, 12
	note G6, 12
	note A6, 12
	note G6, 12
	note F6, 12
	note E6, 12
	note C7, 12
	note G6, 12
	note E7, 12
	note C7, 12
	ret
music_surface_set8_12E:
	instrument 7
	transpose 2
	pitch_env 0
	volume 96, 96
	fine_tune 215
	vol_env 8
	rest 1
music_surface_set8_13D:
	call music_surface_set8_1A4
	loop_set 0, 2
music_surface_set8_143:
	call music_surface_set8_1F9
	note A7, 4
	note B7, 4
	note C8, 4
	note D8, 8
	note G7, 4
	note B7, 8
	note C8, 4
	note D8, 8
	note G8, 4
	note F8, 4
	note E8, 4
	note D8, 4
	note E8, 4
	note F8, 4
	note Fs8, 4
	vol_env 4
	note G8, 24
	vol_env 8
	call music_surface_set8_1F9
	note G8, 4
	note G8, 4
	note G8, 4
	note G7, 4
	note G7, 4
	note G7, 4
	note G8, 4
	note G8, 4
	note G8, 4
	note G7, 4
	note G7, 4
	note G7, 4
	note C9, 4
	note B8, 4
	note A8, 4
	note G8, 4
	note F8, 4
	note E8, 4
	note D8, 4
	note C8, 4
	note B7, 4
	vol_env 4
	note C8, 12
	vol_env 8
	loop 0, music_surface_set8_143
	jump music_surface_set8_13D
music_surface_set8_1A4:
	loop_set 1, 2
music_surface_set8_1A7:
	loop_set 0, 2
music_surface_set8_1AA:
	call music_surface_set8_21E
	call music_surface_set8_231
	call music_surface_set8_21E
	call music_surface_set8_246
	loop 0, music_surface_set8_1AA
	note D7, 12
	note E7, 12
	note D7, 12
	note D7, 12
	note D7, 4
	note Ds7, 4
	note E7, 4
	note F7, 4
	note G7, 4
	note A7, 4
	note B7, 4
	note C8, 4
	note D8, 4
	note E8, 12
	note F8, 8
	note E8, 4
	note D8, 8
	note C8, 12
	note B7, 4
	note C8, 8
	note D8, 4
	note A7, 12
	note Gs7, 8
	vol_env 4
	note G7, 28
	vol_env 8
	call music_surface_set8_21E
	call music_surface_set8_246
	loop 1, music_surface_set8_1A7
	ret
music_surface_set8_1F9:
	note E8, 4
	note F8, 4
	note Fs8, 4
	note G8, 8
	note C8, 4
	note E8, 8
	note D8, 4
	note C8, 8
	note B7, 4
	note A7, 4
	note B7, 4
	note C8, 4
	note D8, 4
	note Ds8, 4
	note E8, 4
	vol_env 4
	note F8, 24
	vol_env 8
	ret
music_surface_set8_21E:
	note E7, 12
	note G7, 12
	note A7, 12
	note G7, 12
	note E7, 8
	note G7, 4
	note A7, 12
	note C8, 12
	note C8, 12
	ret
music_surface_set8_231:
	note A7, 12
	note A7, 12
	note G7, 12
	note E7, 12
	note F7, 8
	note G7, 4
	note A7, 8
	vol_env 4
	note B7, 28
	vol_env 8
	ret
music_surface_set8_246:
	note A7, 8
	note G7, 4
	note A7, 8
	note B7, 12
	note C8, 12
	note D8, 4
	note E8, 12
	note D8, 8
	note C8, 16
	note C8, 12
	ret
music_surface_set8_25B:
	instrument 23
	transpose -5
	pitch_env 0
	fine_tune 205
	rest 1
	vol_env 8
music_surface_set8_267:
	loop_set 1, 2
music_surface_set8_26A:
	volume 119, 119
	loop_set 0, 2
music_surface_set8_270:
	call music_surface_set8_347
	call music_surface_set8_32D
	call music_surface_set8_347
	call music_surface_set8_33A
	loop 0, music_surface_set8_270
	call music_surface_set8_2FE
	call music_surface_set8_347
	call music_surface_set8_33A
	loop 1, music_surface_set8_26A
	volume 96, 96
	vol_env 4
	call music_surface_set8_29D
	call music_surface_set8_29D
	vol_env 8
	jump music_surface_set8_267
music_surface_set8_29D:
	rest 8
	note C9, 4
	rest 12
	note C9, 12
	note C9, 8
	note C9, 4
	rest 8
	note A8, 4
	rest 12
	note A8, 12
	note A8, 8
	note A8, 4
	rest 8
	note D9, 4
	rest 12
	note D9, 12
	note D9, 8
	note D9, 4
	rest 8
	note G8, 4
	rest 12
	note G8, 12
	note G8, 8
	note G8, 4
	rest 8
	note C9, 4
	rest 12
	note C9, 12
	note C9, 8
	note C9, 4
	rest 8
	note A8, 4
	rest 12
	note A8, 12
	note A8, 8
	note A8, 4
	rest 8
	note G8, 4
	rest 8
	note G8, 4
	note G8, 8
	note Gs8, 4
	note A8, 8
	note B8, 4
	note C9, 8
	note D9, 4
	note E9, 8
	note C9, 28
	ret
music_surface_set8_2FE:
	rest 8
	note D8, 4
	rest 12
	vol_env 4
	note D8, 24
	vol_env 8
	note C8, 8
	note G7, 4
	note E8, 8
	vol_env 4
	note C8, 28
	vol_env 8
	rest 8
	note E8, 4
	rest 12
	note F8, 12
	note Fs8, 12
	note G8, 8
	note G8, 4
	note A8, 8
	vol_env 4
	note G8, 28
	vol_env 8
	ret
music_surface_set8_32D:
	note D8, 8
	note E8, 4
	note F8, 8
	vol_env 4
	note G8, 28
	vol_env 8
	ret
music_surface_set8_33A:
	note D8, 8
	note C8, 4
	note B7, 8
	vol_env 4
	note C8, 28
	vol_env 8
	ret
music_surface_set8_347:
	note G7, 8
	note A7, 4
	note D8, 8
	note C8, 4
	rest 8
	note C8, 4
	rest 8
	note C8, 4
	note G7, 8
	note A7, 4
	note C8, 8
	note D8, 4
	rest 8
	note E8, 4
	rest 8
	note G8, 4
	rest 8
	note F8, 4
	note E8, 8
	note D8, 4
	note E8, 12
	note C8, 12
	ret
music_surface_set8_374:
	instrument 23
	transpose -10
	pitch_env 0
	fine_tune 205
	vol_env 8
	rest 1
music_surface_set8_380:
	loop_set 1, 2
music_surface_set8_383:
	volume 119, 119
	loop_set 0, 2
music_surface_set8_389:
	call music_surface_set8_347
	call music_surface_set8_32D
	call music_surface_set8_347
	call music_surface_set8_33A
	loop 0, music_surface_set8_389
	call music_surface_set8_2FE
	call music_surface_set8_347
	call music_surface_set8_33A
	loop 1, music_surface_set8_383
	volume 96, 96
	vol_env 4
	call music_surface_set8_29D
	call music_surface_set8_29D
	vol_env 8
	jump music_surface_set8_380
music_surface_set8_3B6:
	volume 103, 103
	instrument 19
	vol_env 2
	pitch_env 0
	transpose -24
	fine_tune 210
	rest 1
music_surface_set8_3C5:
	call music_surface_set8_1A4
	loop_set 0, 4
music_surface_set8_3CB:
	note C8, 12
	note G7, 12
	note E8, 12
	note C8, 12
	note D8, 12
	note G7, 12
	note F8, 12
	note D8, 12
	note E8, 12
	note G8, 12
	note F8, 12
	note E8, 12
	note C8, 12
	note B7, 12
	note E8, 12
	note C8, 12
	loop 0, music_surface_set8_3CB
	jump music_surface_set8_3C5
	.byte $8C, $22, $00, $8C, $28, $00, $8A, $08, $5B, $04, $8A, $08, $5B, $04, $5B, $08, $5C, $04, $5D, $08, $5F, $04, $8C, $0C, $00, $8D, $8A, $08, $62, $10, $62, $0C, $62, $0C, $8D, $8A, $08, $60, $10, $60, $0C, $60, $0C, $8D, $8A, $08, $5D, $10, $5D, $0C, $5D, $0C, $8D	; unreachable
music_surface_set8_427:
	vol_env 2
	transpose 3
	rest 1
music_surface_set8_42D:
	loop_set 2, 2
music_surface_set8_430:
	loop_set 1, 2
music_surface_set8_433:
	loop_set 0, 7
music_surface_set8_436:
	call music_surface_set8_519
	loop 0, music_surface_set8_436
	instrument 18
	volume 56, 56
	note C7, 12
	volume 40, 40
	note C7, 8
	note C7, 4
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 4
	note C7, 4
	instrument 6
	note A7, 8
	note F7, 4
	loop 1, music_surface_set8_433
	loop_set 0, 6
music_surface_set8_463:
	call music_surface_set8_53D
	loop 0, music_surface_set8_463
	note C7, 8
	note C7, 4
	note C7, 8
	note C7, 4
	rest 8
	note C7, 4
	instrument 6
	note A7, 4
	note F7, 4
	note C7, 4
	call music_surface_set8_519
	call music_surface_set8_519
	call music_surface_set8_519
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 4
	note C7, 4
	note C7, 8
	note C7, 4
	instrument 6
	note A7, 4
	note A7, 4
	note A7, 4
	note F7, 4
	note F7, 4
	note C7, 4
	loop 2, music_surface_set8_430
	loop_set 1, 2
music_surface_set8_4AB:
	loop_set 0, 7
music_surface_set8_4AE:
	call music_surface_set8_501
	loop 0, music_surface_set8_4AE
	volume 96, 96
	instrument 6
	note A7, 4
	note A7, 4
	note A7, 4
	note F7, 8
	note C7, 4
	loop_set 0, 4
music_surface_set8_4C7:
	call music_surface_set8_501
	loop 0, music_surface_set8_4C7
	loop_set 0, 2
music_surface_set8_4D1:
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 4
	note C7, 4
	instrument 6
	note C7, 8
	note C7, 4
	loop 0, music_surface_set8_4D1
	call music_surface_set8_501
	instrument 6
	volume 96, 96
	note A7, 4
	note A7, 4
	note A7, 4
	note F7, 4
	note F7, 4
	note C7, 4
	loop 1, music_surface_set8_4AB
	jump music_surface_set8_42D
music_surface_set8_501:
	instrument 18
	volume 56, 56
	note C7, 8
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 8
	instrument 18
	volume 40, 40
	note C7, 4
	ret
music_surface_set8_519:
	instrument 18
	volume 56, 56
	note C7, 12
	volume 40, 40
	note C7, 8
	note C7, 4
	volume 56, 56
	note C7, 8
	instrument 5
	volume 96, 96
	note C7, 4
	note C7, 8
	instrument 18
	volume 40, 40
	note C7, 4
	ret
music_surface_set8_53D:
	instrument 18
	volume 56, 56
	note C7, 8
	volume 40, 40
	note C7, 4
	instrument 5
	volume 96, 96
	note C7, 8
	note C7, 4
	ret
music_surface_set8_end:
