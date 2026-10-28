; sfx_slot2a (song $25)  ROM $08:F330, 45 bytes. slot $2A; not heard
sfx_slot2a:
	.word sfx_slot2a_end - sfx_slot2a_hdr
sfx_slot2a_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot2a_010 - sfx_slot2a_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot2a_010:
	tempo 155
	player_vol 255
	volume 127, 127
	instrument 15
	vol_env 2
	loop_set 0, 3
sfx_slot2a_01E:
	note G8, 4
	note G8, 4
	note G8, 4
	note G8, 4
	rest 4
	loop 0, sfx_slot2a_01E
	end
sfx_slot2a_end:
