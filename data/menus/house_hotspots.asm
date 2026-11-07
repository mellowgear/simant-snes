; Menu hotspot tables: x1, x2, y1, y2 per entry (entry index -> wMenuSelection), read by ActorProc_2D_MenuHotspots.
HouseHotspots:	; $01:9FB4, home/house.asm
	.byte $10, $1F, $10, $1F
	.byte $20, $2F, $10, $1F
	.byte $30, $3F, $10, $1F
	.byte $00, $00	; end (x1 = x2)
