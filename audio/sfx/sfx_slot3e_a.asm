; sfx_slot3e_a (song $1A)  ROM $08:EE79, 161 bytes. slot $3E of sets 5/9/10; called from $04:C6F8; not heard
sfx_slot3e_a:
	.word sfx_slot3e_a_end - sfx_slot3e_a_hdr
sfx_slot3e_a_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot3e_a_04F - sfx_slot3e_a_hdr	; track 6 (voice 6)
	.word sfx_slot3e_a_010 - sfx_slot3e_a_hdr	; track 7 (voice 7)
sfx_slot3e_a_010:
	tempo 165
	player_vol 255
	volume 72, 72
	vol_env 2
	instrument 0
	note G6, 2
	note C6, 4
	note G7, 3
	note F6, 1
	note D6, 3
	note B6, 3
	note A7, 1
	note C7, 2
	note E6, 4
	note G7, 3
	note F6, 3
	note E7, 1
	note C6, 2
	note D7, 1
	note G6, 8
	note C6, 2
	note E7, 3
	note C6, 2
	note D7, 2
	note G7, 3
	loop_set 0, 10
sfx_slot3e_a_046:
	note E7, 2
	note Ds7, 2
	loop 0, sfx_slot3e_a_046
	end
sfx_slot3e_a_04F:
	volume 127, 127
	vol_env 2
	instrument 11
	transpose -6
	call sfx_slot3e_a_05C
	end
sfx_slot3e_a_05C:
	rest 15
	instrument 11
	note G8, 2
	note F6, 1
	note G6, 2
	note C7, 2
	note F6, 1
	note E8, 1
	note D7, 2
	instrument 2
	note G7, 2
	note F7, 1
	instrument 11
	note G8, 2
	note F6, 1
	instrument 2
	note C8, 2
	note F8, 1
	instrument 11
	note C8, 2
	note E7, 1
	note C8, 5
	note E7, 1
	note E7, 4
	note C9, 5
	note E8, 3
	note D8, 5
	note E8, 2
	note G7, 5
	note C8, 5
	note E7, 1
	note E7, 4
	note C9, 5
	note E8, 3
	ret
sfx_slot3e_a_end:
