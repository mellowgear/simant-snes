QuarterSineTable:	; $01:8020: sine of 0-90 degrees in 64 steps (+1), read 16-bit by home/video.asm
	.word $0000, $0648, $0C8F, $12D5, $1917, $1F56, $2590, $2BC4
	.word $31F1, $3817, $3E33, $4447, $4A50, $504D, $563E, $5C22
	.word $61F7, $67BD, $6D74, $7319, $78AD, $7E2E, $839C, $88F5
	.word $8E39, $9368, $987F, $9D7F, $A267, $A736, $ABEB, $B085
	.word $B504, $B968, $BDAE, $C1D8, $C5E4, $C9D1, $CD9F, $D14D
	.word $D4DB, $D848, $DB94, $DEBE, $E1C5, $E4AA, $E76B, $EA09
	.word $EC83, $EED8, $F109, $F314, $F4FA, $F6BA, $F853, $F9C7
	.word $FB14, $FC3B, $FD3A, $FE13, $FEC4, $FF4E, $FFB1, $FFEC
	.word $FFFF
