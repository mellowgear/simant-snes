; sfx_set4_slot3e (song $3E)  ROM $08:F44D, 30 bytes. set 4 slot $3E; not heard
sfx_set4_slot3e:
	.word sfx_set4_slot3e_end - sfx_set4_slot3e_hdr
sfx_set4_slot3e_hdr:
	.word 0	; track 0 (voice 0)
	.word 0	; track 1 (voice 1)
	.word 0	; track 2 (voice 2)
	.word 0	; track 3 (voice 3)
	.word 0	; track 4 (voice 4)
	.word 0	; track 5 (voice 5)
	.word sfx_set4_slot3e_014 - sfx_set4_slot3e_hdr	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
	.byte $84, $E6, $8F, $FF	; unreachable
sfx_set4_slot3e_014:
	volume 127, 127
	instrument 22
	vol_env 4
	note E8, 40
	end
sfx_set4_slot3e_end:
