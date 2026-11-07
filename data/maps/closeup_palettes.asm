; Close-up palettes per map (index = wMapNumber), read by home/view_setup.asm: BG rows ($80 bytes) and
; sprite rows ($40 bytes) in data/palettes/palettes.asm.
CloseUpBgPalBanks:	; $01:99FF
	.byte ^Level6SurfaceBgPalette, ^Level5SurfaceBgPalette, ^Level8SurfaceBgPalette, ^Level7SurfaceBgPalette
	.byte ^Level4SurfaceBgPalette, ^Level3SurfaceBgPalette, ^Level1SurfaceBgPalette, ^Level2SurfaceBgPalette
	.byte ^YardSurfaceBgPalette, ^YardSurfaceBgPalette, ^YardSurfaceBgPalette, ^Level4SurfaceBgPalette
	.byte ^Level4SurfaceBgPalette, ^Level4SurfaceBgPalette, ^Level4SurfaceBgPalette, ^Level4SurfaceBgPalette
CloseUpBgPalPtrs:	; $01:9A0F
	.word .loword(Level6SurfaceBgPalette), .loword(Level5SurfaceBgPalette), .loword(Level8SurfaceBgPalette), .loword(Level7SurfaceBgPalette)
	.word .loword(Level4SurfaceBgPalette), .loword(Level3SurfaceBgPalette), .loword(Level1SurfaceBgPalette), .loword(Level2SurfaceBgPalette)
	.word .loword(YardSurfaceBgPalette), .loword(YardSurfaceBgPalette), .loword(YardSurfaceBgPalette), .loword(Level4SurfaceBgPalette)
	.word .loword(Level4SurfaceBgPalette), .loword(Level4SurfaceBgPalette), .loword(Level4SurfaceBgPalette), .loword(Level4SurfaceBgPalette)
CloseUpObjPalBanks:	; $01:9A2F
	.byte ^Level6SurfaceObjPalette, ^Level5SurfaceObjPalette, ^Level8SurfaceObjPalette, ^Level7SurfaceObjPalette
	.byte ^Level4SurfaceObjPalette, ^Level3SurfaceObjPalette, ^Level1SurfaceObjPalette, ^Level2SurfaceObjPalette
	.byte ^YardSurfaceObjPalette, ^YardSurfaceObjPalette, ^YardSurfaceObjPalette, ^Level4SurfaceObjPalette
	.byte ^Level4SurfaceObjPalette, ^Level4SurfaceObjPalette, ^Level4SurfaceObjPalette, ^Level4SurfaceObjPalette
CloseUpObjPalPtrs:	; $01:9A3F
	.word .loword(Level6SurfaceObjPalette), .loword(Level5SurfaceObjPalette), .loword(Level8SurfaceObjPalette), .loword(Level7SurfaceObjPalette)
	.word .loword(Level4SurfaceObjPalette), .loword(Level3SurfaceObjPalette), .loword(Level1SurfaceObjPalette), .loword(Level2SurfaceObjPalette)
	.word .loword(YardSurfaceObjPalette), .loword(YardSurfaceObjPalette), .loword(YardSurfaceObjPalette), .loword(Level4SurfaceObjPalette)
	.word .loword(Level4SurfaceObjPalette), .loword(Level4SurfaceObjPalette), .loword(Level4SurfaceObjPalette), .loword(Level4SurfaceObjPalette)
