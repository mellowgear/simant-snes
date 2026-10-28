; sfx_slot4e (song $35)  ROM $08:F35F, 38 bytes. slot $4E; called from $04:A581/$04:A5C1; not heard
sfx_slot4e:
	.word sfx_slot4e_end - sfx_slot4e_hdr
sfx_slot4e_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_slot4e_010 - sfx_slot4e_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_slot4e_010:
	tempo 240
	player_vol 255
	transpose 0
	volume 127, 127
	instrument 11
	note C7, 7
	note B6, 7
	note F6, 7
	note E7, 7
	note B6, 7
	end
sfx_slot4e_end:
