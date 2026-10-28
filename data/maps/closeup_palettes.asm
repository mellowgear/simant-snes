; Close-up palettes per map (index = wMapNumber), read by home/view_setup.asm: BG rows ($80 bytes) and
; sprite rows ($40 bytes) in data/palettes/palettes.asm.
CloseUpBgPalBanks:	; $01:99FF
	.byte ^Palette07_8740, ^Palette07_87C0, ^Palette07_8840, ^Palette07_88C0
	.byte ^Palette07_8940, ^Palette07_89C0, ^Palette07_8A40, ^Palette07_8AC0
	.byte ^Palette07_8B40, ^Palette07_8B40, ^Palette07_8B40, ^Palette07_8940
	.byte ^Palette07_8940, ^Palette07_8940, ^Palette07_8940, ^Palette07_8940
CloseUpBgPalPtrs:	; $01:9A0F
	.word .loword(Palette07_8740), .loword(Palette07_87C0), .loword(Palette07_8840), .loword(Palette07_88C0)
	.word .loword(Palette07_8940), .loword(Palette07_89C0), .loword(Palette07_8A40), .loword(Palette07_8AC0)
	.word .loword(Palette07_8B40), .loword(Palette07_8B40), .loword(Palette07_8B40), .loword(Palette07_8940)
	.word .loword(Palette07_8940), .loword(Palette07_8940), .loword(Palette07_8940), .loword(Palette07_8940)
CloseUpObjPalBanks:	; $01:9A2F
	.byte ^Palette07_8BC0, ^Palette07_8C00, ^Palette07_8C40, ^Palette07_8C80
	.byte ^Palette07_8CC0, ^Palette07_8D00, ^Palette07_8D40, ^Palette07_8D80
	.byte ^Palette07_8DC0, ^Palette07_8DC0, ^Palette07_8DC0, ^Palette07_8CC0
	.byte ^Palette07_8CC0, ^Palette07_8CC0, ^Palette07_8CC0, ^Palette07_8CC0
CloseUpObjPalPtrs:	; $01:9A3F
	.word .loword(Palette07_8BC0), .loword(Palette07_8C00), .loword(Palette07_8C40), .loword(Palette07_8C80)
	.word .loword(Palette07_8CC0), .loword(Palette07_8D00), .loword(Palette07_8D40), .loword(Palette07_8D80)
	.word .loword(Palette07_8DC0), .loword(Palette07_8DC0), .loword(Palette07_8DC0), .loword(Palette07_8CC0)
	.word .loword(Palette07_8CC0), .loword(Palette07_8CC0), .loword(Palette07_8CC0), .loword(Palette07_8CC0)
