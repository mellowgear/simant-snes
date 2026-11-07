; Short UI strings (TX_ codes) and menu hotspot tables: x1, x2, y1, y2 per entry (entry index -> wMenuSelection), read by ActorProc_2D_MenuHotspots.
TextStatusBar_AntIcon:	; $01:9B4A, home/text.asm status bar labels
	.byte $F4, $60, TX_END
TextStatusBar_Swatch:	; $01:9B4D
	.byte $04, $05, TX_END
TextStatusBar_9B50:	; $01:9B50, no reader found
	.byte $F5, TX_END
TextStatusBar_NoLives:	; $01:9B52
	.byte $0E, $0F, TX_END
ControlPanelHotspots:	; $01:9B55, home/control_panel.asm
	.byte $1C, $2C, $24, $34
	.byte $1C, $2C, $34, $44
	.byte $1C, $2C, $4C, $5C
	.byte $A8, $F0, $24, $4C
	.byte $00, $48, $88, $B0
	.byte $B8, $FF, $88, $B0
	.byte $00, $00	; end (x1 = x2)
TextControlPanel_RatioMark:	; $01:9B6F
	.byte $EE, TX_END
TextControlPanel_CountMark:	; $01:9B71
	.byte $ED, TX_END
TextEvalMenuBar:	; $01:9B73, home/evaluation.asm
	.byte TX_END
TextEvalBox:	; $01:9B74
	.byte TX_NEXT, TX_NEXT, TX_NEXT, TX_NEXT, TX_NEXT, TX_END
EvalMenuHotspots:	; $01:9B7A
	.byte $08, $38, $A4, $B3
	.byte $48, $78, $A4, $B3
	.byte $88, $B8, $A4, $B3
	.byte $C8, $F8, $A4, $B3
	.byte $08, $38, $B4, $C3
	.byte $48, $78, $B4, $C3
	.byte $88, $B8, $B4, $C3
	.byte $C8, $F8, $B4, $C3
	.byte $08, $38, $C4, $D3
	.byte $48, $78, $C4, $D3
	.byte $88, $B8, $C4, $D3
	.byte $C8, $F8, $C4, $D3
	.byte $00, $00	; end (x1 = x2)
