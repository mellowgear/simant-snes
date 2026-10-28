DpadScrollXTable:	; $01:8000: cursor X step per d-pad state (JOY1H & $0F); bit 7 = left
	.byte $00, $01, $81, $00, $00, $01, $81, $00, $00, $01, $81, $00, $00, $01, $81, $00
DpadScrollYTable:	; $01:8010: cursor Y step per d-pad state; bit 7 = up
	.byte $00, $00, $00, $00, $01, $01, $01, $01, $81, $81, $81, $81, $00, $00, $00, $00
