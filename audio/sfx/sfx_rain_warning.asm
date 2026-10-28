; sfx_rain_warning (song $22)  ROM $08:F0BC, 118 bytes. slot $28: "It is about to rain" popup (heard)
sfx_rain_warning:
	.word sfx_rain_warning_end - sfx_rain_warning_hdr
sfx_rain_warning_hdr:
	.word sfx_rain_warning_010 - sfx_rain_warning_hdr	; track 0 (voice 0)
	.word sfx_rain_warning_036 - sfx_rain_warning_hdr	; track 1 (voice 1)
	.word sfx_rain_warning_010 - sfx_rain_warning_hdr	; track 2 (voice 2)
	.word sfx_rain_warning_036 - sfx_rain_warning_hdr	; track 3 (voice 3)
	.word sfx_rain_warning_010 - sfx_rain_warning_hdr	; track 4 (voice 4)
	.word sfx_rain_warning_036 - sfx_rain_warning_hdr	; track 5 (voice 5)
	.word 0	; track 6 (voice 6)
	.word 0	; track 7 (voice 7)
sfx_rain_warning_010:
	tempo 225
	player_vol 159
	instrument 12
	transpose -17
	volume 0, 0
	vol_slide 60, 127, 127
	note D5, 30
	note A5, 30
	note D5, 30
	note D5, 30
	note C5, 30
	note B4, 30
	vol_slide 90, 0, 0
	note A5, 30
	note D5, 30
	note Fs5, 30
	end
sfx_rain_warning_036:
	instrument 12
	transpose -12
	volume 0, 0
	vol_slide 60, 127, 127
	note D5, 30
	note A5, 30
	note D5, 30
	note A5, 5
	note F5, 5
	note C6, 5
	note A5, 5
	note G5, 5
	note F5, 5
	note E5, 5
	note D5, 5
	note C5, 5
	note B4, 5
	note A4, 5
	note G4, 5
	note Fs4, 5
	note E5, 5
	note C5, 5
	note B4, 5
	note A4, 5
	note G4, 5
	vol_slide 90, 0, 0
	note A4, 30
	note D4, 30
	note Fs4, 30
	end
sfx_rain_warning_end:
