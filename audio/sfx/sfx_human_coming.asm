; sfx_human_coming (song $1E)  ROM $08:EFFE, 32 bytes. slot $40 of sets 9/10, port 2/3: "Human is coming!"
sfx_human_coming:
	.word sfx_human_coming_end - sfx_human_coming_hdr
sfx_human_coming_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_human_coming_010 - sfx_human_coming_hdr	; track 6 (voice 6)
	.word sfx_human_coming_010 - sfx_human_coming_hdr	; track 7 (voice 7)
sfx_human_coming_010:
	tempo 255
	player_vol 255
	transpose 0
	volume 127, 127
	instrument 8
	vol_env 4
	note C4, 64
	end
sfx_human_coming_end:
