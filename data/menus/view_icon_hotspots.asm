; Short UI strings (TX_ codes) and menu hotspot tables: x1, x2, y1, y2 per entry (entry index -> wMenuSelection), read by ActorProc_2D_MenuHotspots.
TextViewMenuBarTop:	; $01:9A8F, blank box rows, DrawViewMenuBar; runs on into the next
	.byte TX_NEXT
TextViewMenuBar:	; $01:9A90
	.byte TX_END
TextOverviewMenuBar:	; $01:9A91
	.byte TX_END
ViewIconColumnHotspots:	; $01:9A92, SpawnViewIconsColumn; last entry is the whole screen
	.byte $10, $1F, $10, $1F
	.byte $10, $1F, $20, $2F
	.byte $10, $1F, $30, $3F
	.byte $10, $1F, $40, $4F
	.byte $10, $1F, $50, $5F
	.byte $10, $1F, $60, $6F
	.byte $00, $FF, $00, $C0
	.byte $00, $00	; end (x1 = x2)
ViewIconRowHotspots:	; $01:9AB0, SpawnViewIconsRow
	.byte $10, $1F, $08, $17
	.byte $20, $2F, $08, $17
	.byte $30, $3F, $08, $17
	.byte $40, $4F, $08, $17
	.byte $50, $5F, $08, $17
	.byte $60, $6F, $08, $17
	.byte $00, $00	; end (x1 = x2)
