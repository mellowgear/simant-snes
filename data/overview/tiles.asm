OccupantTiles:	; $01:EC7F: read 16-bit by home/overview.asm
	.word $0000, $0000, $0002, $0002, $0004, $0004, $0006, $0006
	.word $0008, $000A, $000C, $000E, $8008, $400E, $400C, $400A
	.word $0020, $0022, $0024, $0026, $8020, $4026, $4024, $4022
	.word $0028, $002A, $002C, $002E, $8028, $402E, $402C, $402A
	.word $0040, $0042, $0044, $0046, $8040, $4046, $4044, $4042
	.word $0048, $004A, $004C, $004E, $8048, $404E, $404C, $404A
	.word $0060, $0062, $0064, $0066, $8060, $4066, $4064, $4062
	.word $0068, $006A, $006C, $006E, $8068, $406E, $406C, $406A
	.word $0040, $0042, $0044, $0046, $8040, $4046, $4044, $4042
	.word $0088, $008A, $008C, $008E, $8088, $408E, $408C, $408A
	.word $00A0, $00A2, $00A4, $00A6, $80A0, $40A6, $40A4, $40A2
	.word $00A8, $00AA, $00AC, $00AE, $80A8, $40AE, $40AC, $40AA
	.word $00C0, $00C2, $00C4, $00C6, $80C0, $40C6, $40C4, $40C2
	.word $00C8, $00CA, $00CC, $00CE, $80C8, $40CE, $40CC, $40CA
	.word $00E0, $00E2, $00E4, $00E6, $80E0, $40E6, $40E4, $40E2
	.word $00E8, $00EA, $00EC, $00EE, $80E8, $40EE, $40EC, $40EA
SurfaceTerrainTiles:	; $01:ED7F: tile map entries, read by home/overview.asm
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $28E8, $28EA, $28EC, $28EE, $2CE8, $2CEA, $2CEC, $2CEE
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $2F80, $2F80, $2F80, $2F80, $2F80, $2F80, $2F80, $2F80
	.word $2F80, $2F80, $2F80, $2F80, $2F80, $2F80, $2F80, $2F80
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $2BE8, $2BEA, $2BEC, $2BEE, $23E6, $23E6, $23E6, $23E6
	.word $2BE0, $2BA2, $2BA2, $2BA2, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $2BC0, $2BC2, $2BC4, $2BC6, $2BC8, $2BCA, $2BCC, $2BCE
	.word $2BA8, $2BAA, $2BAC, $2BAE, $2880, $2882, $2884, $2886
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
NestTerrainTiles:	; $01:EE7F: tile map entries, read by home/overview.asm
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $2BE8, $2BEA, $2BEC, $2BEE, $2BE0, $23E6, $23E6, $23E6
	.word $2B80, $23E6, $23E6, $23E6, $2B82, $2B82, $2B82, $2B82
	.word $37CC, $37CA, $37C8, $37C6, $37C4, $37C2, $37C0, $37AE
	.word $37AC, $37AA, $37A8, $37A6, $37A4, $37A2, $37A0, $23E6
	.word $2B8A, $2B8A, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6
	.word $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $23E6, $37CC
	.word $37CA, $37C8, $37C6, $37C4, $37C2, $37C0, $37AE, $37AC
	.word $37AA, $37A8, $37A6, $37A4, $37A2, $37A0, $23E6, $2B8A
	.word $2B8A
OverviewBorderTiles:	; $01:EF41: tile map entries; per-map base = MapOverviewTileOffsets
	.word $2B82, $2B84, $2B82, $2B84
	.word $2B8C, $2B8C, $2B8E, $2B8E
	.word $2F86, $2F88, $2F86, $2F88
