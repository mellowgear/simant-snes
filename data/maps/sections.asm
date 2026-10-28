SectionIndoorAreas:	; $01:8143: indoor area per yard section (8 per row; index = Y*8 + X)
	.byte $01, $01, $01, $00, $00, $00, $00, $00
	.byte $01, $01, $01, $00, $00, $00, $00, $00
	.byte $01, $01, $01, $00, $00, $00, $00, $00
	.byte $01, $01, $00, $00, $00, $00, $00, $00
	.byte $01, $01, $00, $00, $00, $00, $00, $00
	.byte $01, $01, $00, $00, $00, $00, $00, $00
	.byte $01, $01, $00, $00, $00, $00, $00, $00
SectionMapNumbers:	; $01:817B: map number per yard section
	.byte $0D, $0E, $0E, $08, $0A, $09, $08, $0A
	.byte $0F, $0F, $0F, $09, $08, $0A, $09, $08
	.byte $0F, $0F, $0F, $0A, $09, $08, $0A, $09
	.byte $0B, $0C, $09, $08, $0A, $09, $08, $0A
	.byte $0B, $0C, $0A, $09, $08, $0A, $09, $08
	.byte $0B, $0C, $08, $0A, $09, $08, $0A, $09
	.byte $0B, $0C, $09, $08, $0A, $09, $08, $0A
MapOverviewTileOffsets:	; $01:81B3: per map: offset into OverviewBorderTiles (data/overview/tiles.asm)
	.word $0000, $0000, $0000, $0000, $0010, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0010, $0010, $0008, $0008, $0008
