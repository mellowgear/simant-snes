; sfx_house (song $24)  ROM $08:F154, 28 bytes. slot $46 of sets 9/10, heard on entering the house view
sfx_house:
	.word sfx_house_end - sfx_house_hdr
sfx_house_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word sfx_house_010 - sfx_house_hdr	; track 7 (voice 7)
sfx_house_010:
	tempo 120
	player_vol 255
	volume 127, 127
	instrument 25
	note F6, 32
	end
sfx_house_end:
