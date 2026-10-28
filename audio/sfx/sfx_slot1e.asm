; sfx_slot1e (song $1B)  ROM $08:EDA0, 215 bytes. slot $1E; not heard
sfx_slot1e:
	.word sfx_slot1e_end - sfx_slot1e_hdr
sfx_slot1e_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word sfx_slot1e_010 - sfx_slot1e_hdr	; track 5 (voice 5)
	.word sfx_slot1e_036 - sfx_slot1e_hdr	; track 6 (voice 6)
	.word sfx_slot1e_05A - sfx_slot1e_hdr	; track 7 (voice 7)
sfx_slot1e_010:
	tempo 100
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 1
	transpose 14
	call sfx_slot1e_0B2
	rest 4
	transpose 16
	call sfx_slot1e_0B2
	rest 2
	transpose 15
	call sfx_slot1e_0B2
	rest 4
	transpose 17
	call sfx_slot1e_0B2
	end
sfx_slot1e_036:
	volume 127, 127
	vol_env 3
	rest 7
	instrument 1
	transpose 10
	call sfx_slot1e_0B2
	rest 1
	transpose 12
	call sfx_slot1e_0B2
	rest 2
	transpose 11
	call sfx_slot1e_0B2
	rest 1
	transpose 13
	call sfx_slot1e_0B2
	end
sfx_slot1e_05A:
	volume 127, 127
	vol_env 2
	call sfx_slot1e_063
	end
sfx_slot1e_063:
	instrument 2
	note G7, 2
	note F7, 1
	note G8, 2
	note C9, 4
	rest 6
	instrument 11
	note G8, 2
	note F6, 1
	note G6, 2
	note C7, 2
	note F6, 1
	note E8, 1
	note D7, 2
	rest 16
	instrument 2
	note G7, 2
	note F7, 1
	instrument 11
	rest 16
	note G8, 2
	note F6, 1
	instrument 2
	note C8, 2
	note F8, 1
	instrument 11
	note C8, 2
	note E7, 1
	rest 6
	instrument 11
	note C8, 2
	instrument 2
	note F8, 2
	rest 8
	instrument 11
	note C9, 4
	note E8, 2
	instrument 2
	note B8, 2
	ret
sfx_slot1e_0B2:
	note C7, 2
	note G6, 2
	note G7, 2
	note F7, 1
	note G6, 1
	note C6, 1
	note C7, 2
	note G6, 2
	note F6, 1
	note C6, 1
	note E6, 1
	note C6, 3
	note C6, 3
	note C6, 1
	note G6, 1
	note C6, 1
	note G6, 2
	note E6, 1
	ret
sfx_slot1e_end:
