; Menu hotspot tables: x1, x2, y1, y2 per entry (entry index -> wMenuSelection), read by ActorProc_2D_MenuHotspots.
EncyclopediaHotspots:	; $01:89C5, home/encyclopedia.asm
	.byte $30, $90, $24, $34
	.byte $30, $90, $34, $44
	.byte $30, $90, $44, $54
	.byte $30, $90, $54, $64
	.byte $30, $90, $64, $74
	.byte $30, $90, $74, $84
	.byte $B0, $F0, $60, $70
	.byte $B0, $F0, $70, $80
	.byte $00, $00	; end (x1 = x2)
