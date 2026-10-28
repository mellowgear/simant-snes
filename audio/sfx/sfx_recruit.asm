; sfx_recruit (song $2B)  ROM $08:F2C8, 38 bytes. slot $36: X button recruit (Recruit 5/10/All) menu
sfx_recruit:
	.word sfx_recruit_end - sfx_recruit_hdr
sfx_recruit_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_recruit_010 - sfx_recruit_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_recruit_010:
	tempo 255
	player_vol 255
	volume 127, 127
	vol_env 2
	instrument 16
	note G8, 6
	rest 6
	note G8, 6
	rest 6
	note G8, 36
	end
sfx_recruit_end:
