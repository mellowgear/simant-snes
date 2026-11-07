SpriteFramePtrs:	; $01:EF59: per sprite kind (x2): ACTOR_FRAMES pointer, read by engine/ui/actors.asm
	.word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
	.word $0000, $014C, $0100, $0180, $0140, $0180, $0000, $0000
	.word $0000, $01C0, $0100, $0100, $0000, $0000, $0100, $0000
	.word $0000, $0008, $0000, $0000, $0000, $0000, $0080, $0000
	.word $0000, $0000, $0000, $0000, $0084, $0004, $0140, $0020
	.word $0020, $0022, $0022, $014C, $0002, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0028, $0000, $0000, $0000, $0000
	.word $0058, $0000, $000A, $01CC, $0000, $0000, $00C4, $0004
	.word $0008, $0000, $0184, $0040, $0066, $0000, $0140, $0000
	.word $0100, $0108, $0100, $0108, $0000, $0000, $0000, $0000
	.word $0088, $0000, $0040, $0080, $00C0, $0100, $00C0, $0000
	.word $0000, $0000, $0000, $0000, $0100, $0100, $00CC, $0000
	.word $004C, $0000, $0000, $0008, $0000, $0000, $0000, $000E
	.word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0000, $0180
SpriteFrameBanks:	; $01:F043: per sprite tile: ACTOR_BANK, read by engine/ui/actors.asm
	.byte $00, $00, $18, $00, $00, $00, $00, $00, $00, $1E, $9E, $9E, $9F, $9E, $1F, $9E
	.byte $9F, $9F, $9E, $9E, $00, $9F, $9E, $9F, $98, $98, $00, $9E, $9F, $00, $9C, $00
	.byte $00, $9F, $9D, $9E, $9E, $9D, $9F, $00, $00, $00, $00, $18, $18, $00, $00, $00
	.byte $00, $00, $00, $10, $00, $00, $00, $00, $18, $00, $00, $9C, $00, $00, $00, $1C
	.byte $98, $00, $98, $98, $1D, $00, $17, $00, $98, $88, $90, $9E, $90, $90, $00, $90
	.byte $90, $10, $10, $10, $11, $10, $9B, $00, $18, $00, $90, $B0, $90, $B0, $10, $94
	.byte $10, $10, $00, $98, $00, $00, $00, $1D, $10, $10, $00, $00, $00, $00, $00, $00
	.byte $00, $00, $99, $00, $18, $C0, $C4, $C8, $C4, $C0, $C4, $C8, $C4, $C2, $C6, $CA
	.byte $C6, $C2, $C6, $CA, $C6, $E0, $E4, $E8, $E4, $E0, $E4, $E8, $E4, $E2, $E6, $EA
	.byte $E6, $E2, $E6, $EA, $E6, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $04, $08, $00, $08, $04, $08, $00, $08, $04, $0C, $00
	.byte $0C, $04, $0C, $00, $0C, $48, $48, $40, $48, $48, $48, $40, $48, $4C, $4C, $44
	.byte $4C, $4C, $4C, $44, $4C, $00, $20, $20, $60, $40, $40, $00, $00, $20, $20, $60
	.byte $60, $60, $40, $40, $00, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $40, $08, $00, $08, $40, $08, $00, $08, $44, $0C, $04
	.byte $0C, $44, $0C, $04, $0C, $48, $48, $48, $48, $48, $48, $48, $48, $4C, $4C, $4C
	.byte $4C, $4C, $4C, $4C, $4C, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $80, $C8, $C0, $C8, $80, $C8, $C0, $C8, $84, $CC, $C4
	.byte $CC, $84, $CC, $C4, $CC, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $00, $40, $08, $40, $00, $40, $08, $40, $04, $44, $0C
	.byte $44, $04, $44, $0C, $44, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $48, $88, $80, $88, $48, $88, $80, $88, $4C, $8C, $84
	.byte $8C, $4C, $8C, $84, $8C, $C0, $C0, $C0, $C0, $C0, $C0, $C0, $C0, $C4, $C4, $C4
	.byte $C4, $C4, $C4, $C4, $C4, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $CC, $CC, $CC
	.byte $CC, $CC, $CC, $CC, $CC, $00, $20, $20, $60, $40, $40, $00, $00, $00, $20, $20
	.byte $60, $40, $40, $00, $00, $00, $00, $00, $40, $40, $40, $40, $00, $00, $00, $00
	.byte $40, $40, $40, $40, $00, $00, $00, $00, $40, $40, $40, $40, $00, $00, $00, $00
	.byte $40, $40, $40, $40, $00
YellowAntGfxBanks:	; $01:F218: read by engine/ui/actor_procs_1.asm into wActorVector+2
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D
	.byte $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1D, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
	.byte $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E, $1E
YellowAntGfxPtrs:	; $01:F308: read by engine/ui/actor_procs_1.asm into wActorVector
	.word $A5AD, $A673, $A71C, $A7B0, $A861, $A927, $A9DC, $AA73
	.word $AB21, $AB9B, $AC0C, $ACF6, $ADF7, $AEF0, $AFF9, $B0EE
	.word $B1BF, $B26C, $B2F8, $B389, $B41F, $B4CC, $B563, $B5F2
	.word $B680, $B729, $B7B9, $B851, $B8F1, $B992, $BA1E, $BAB6
	.word $BB51, $BC36, $BCE2, $BDAB, $BE74, $BF59, $C00A, $C0CD
	.word $C18C, $C262, $C309, $C3C0, $C472, $C548, $C5F9, $C6B0
	.word $C75C, $C808, $C89C, $C936, $C9CC, $CA78, $CB15, $CBB2
	.word $CC4D, $CCF9, $CD8F, $CE25, $CEBF, $CF63, $D002, $D0AC
	.word $D13F, $D205, $D29F, $D340, $D3DA, $D4A0, $D544, $D5E9
	.word $D681, $D739, $D7DC, $D888, $D93C, $D9F4, $DA94, $DB40
	.word $DBE8, $DCCE, $DD7E, $DE4B, $DF14, $DFFA, $E0AF, $E17D
	.word $E242, $E31F, $E3D8, $E4A2, $E554, $E631, $E6E2, $E7AC
	.word $E866, $E958, $EA1D, $EAD4, $EBA7, $EC9A, $ED69, $EE20
	.word $EEED, $EFE7, $F0B7, $F175, $F247, $F339, $F406, $F4C4
	.word $F595, $F5DC, $F663, $F6F7, $F7A8, $F8CA, $F9F2, $FB09
	.word $FC5C, $FDFC, $FF87, $810C, $8297, $8399, $8482, $8547
	.word $8637, $86FD, $879A, $882B, $88D1, $8997, $8A3D, $8AD3
	.word $8B84, $8CDF, $8D64, $8EE8, $8F6D, $90A7, $91CD, $92E6
	.word $9400, $94AD, $9526, $95A9, $9632, $96DF, $9765, $97ED
	.word $9878, $9921, $999E, $9A21, $9AA4, $9B45, $9BC7, $9C4A
	.word $9CD5, $9DBA, $9E5B, $9F24, $9FDC, $A0C1, $A16F, $A234
	.word $A2EE, $A3C4, $A45A, $A50C, $A5B7, $A68D, $A72E, $A7DF
	.word $A88C, $A938, $A9B8, $AA42, $AAD6, $AB82, $AC0F, $AC9C
	.word $AD32, $ADDA, $AE5A, $AEE4, $AF78, $B020, $B09C, $B12C
	.word $B1C0, $B286, $B32E, $B3CB, $B482, $B548, $B5EC, $B684
	.word $B73D, $B7F3, $B8A4, $B941, $BA04, $BAC6, $BB69, $BC07
	.word $BCBE, $BDA4, $BE5E, $BF28, $C003, $C0E9, $C1A5, $C26A
	.word $C347, $C426, $C4E0, $C59C, $C665, $C744, $C801, $C8B8
	.word $C983, $CA75, $CB45, $CBF0, $CCA1, $CD94, $CE70, $CF16
	.word $CFC9, $D0C3, $D197, $D242, $D2F9, $D3EB, $D4BA, $D565
	.word $6400, $6420, $6840, $6C60, $70A0, $74E0, $7900, $7920
	.word $7D20, $7D00, $78E0, $74C0, $7480, $7060, $6C00, $6400
	.word $6420, $6840, $6C60, $70A0, $74E0, $7900, $7920, $7D20
	.word $7D00, $78E0, $74C0, $7480, $7060, $6C00, $0200, $0220
	.word $0240, $0260, $0280, $02A0, $02C0, $02E0, $0300, $02E0
	.word $02C0, $0280, $0260, $0240, $0220, $0200, $0220, $0240
	.word $0260, $0280, $02A0, $02C0, $02E0, $0300, $02E0, $02C0
	.word $0280, $0260, $0240, $0220, $4D24, $0000, $08A0, $0D00
	.word $1140, $19A0, $0205, $0286, $0389, $1127, $2DA5, $6312
	.word $6EB1, $7336, $7B9B, $7FFF, $4D24, $0000, $08A0, $0D00
	.word $1140, $19A0, $0205, $0286, $0389, $1127, $2DA5, $6312
	.word $7336, $7B9B, $7FFF, $7FFF, $4D24, $0000, $08A0, $0D00
	.word $1140, $19A0, $0205, $0286, $0389, $1127, $2DA5, $6312
	.word $7B9B, $7FFF, $7FFF, $7FFF, $4D24, $0000, $08A0, $0D00
	.word $1140, $19A0, $0205, $0286, $0389, $1127, $2DA5, $6312
	.word $7FFF, $7FFF, $7FFF, $7FFF, $0000, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0000, $0000, $1C00, $2440, $2CA0
	.word $34E0, $3D40, $458A, $4DD5, $5A1F, $4E7F, $42DF, $373F
	.word $477F, $5B9F, $6FDF, $7FFF, $0000, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
	.word $0000, $0000, $0000, $0000, $0800, $4840, $3800, $3800
	.word $7840, $3800, $3800, $7840, $3800, $0400, $3C08, $4000
	.word $4844, $807C, $3C84, $4440, $4848, $7C44, $003C, $0804
	.word $4440, $4C48, $8480, $8C88, $0400, $0008, $A500, $2914
	.word $EF25, $B53D, $5A56, $F56B, $706E, $675E, $A03D, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $706B, $F55E, $EB6E, $A04D, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $EB6B, $794D, $707F, $A05E, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $676B, $F53D, $F56E, $A06E, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $EB6B, $704D, $795E, $A07F, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $706B, $EB5E, $F54D, $A06E, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $F56B, $676E, $703D, $A05E, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $A500, $2914
	.word $EF25, $B53D, $5A56, $796B, $EB7F, $EB4D, $A04D, $E014
	.word $672C, $EB41, $6F59, $D466, $7976, $007F, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $0000, $0000, $0000
	.word $0100, $0100, $0100, $0100, $0100, $0100, $0100, $0100
	.word $0100, $0100, $0100, $0000, $0000, $0000, $0000, $0000
	.word $FF00, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF
	.word $FFFF, $FFFF, $FFFF, $00FF, $0000, $AA00, $AA8A, $2A80
	.word $AA8A, $AAA2, $AA28, $AA0A, $AAAA, $AAAB, $EFAA, $BAAE
	.word $BBAE, $AEAA, $AAAA, $BBAB, $AAAA, $ABAA, $AEAE, $ABBA
	.word $ABBA, $AAAE, $BAAA, $AAEE, $ABEB, $AABB, $EAAA, $AAAA
	.word $BAAA, $EBAE, $AEAA, $AAAA, $ABAA, $BAAA, $AEBA, $BAAA
	.word $FBAB, $BAAE, $EBAA, $AAEE, $AAAA, $AAAB, $AABA, $AAAF
	.word $ABAB, $EAAA, $AAAA, $AAAA, $EBBB, $EAAB, $BBAA, $EBAA
	.word $AAAA, $AAAA, $EAAE, $AABE, $EAAA, $AABA, $AAAA, $BEBA
	.word $AABA, $AAEA, $AAAB, $EBAB, $ABAA, $AAEE, $ABFE, $BAAA
	.word $EBAA, $AEBB, $AABA, $AEAA, $A2A8, $A2AA, $AAAA, $8AAA
	.word $AAAA, $AA28, $22AA, $AA22, $A28A, $AA8A, $888A, $A2A2
	.word $AAAA, $AAAA, $AAA8, $AAAA, $8AA2, $AAAA, $0A8A, $AAA2
	.word $88AA, $AA02, $AA2A, $0AAA, $AAAA, $AAA2, $AAA8, $AAA8
	.word $8AAA, $82A8, $AAAA, $2AAA, $AA8A, $A2A2, $AA2A, $0AA2
	.word $AAAA, $A8A2, $AA8A, $AAAA, $A8AA, $2A8A, $8AAA, $AAA2
	.word $AAA2, $AA2A, $AA2A, $22A8, $88AA, $28AA, $AA28, $8AA8
	.word $A0AA, $A2AA, $A28A, $A2AA, $2AA2, $8AA0, $AAAA, $A2A2
	.word $A2AA, $A2A2, $AA0A, $A8A8, $AEBA, $AAAA, $AEBA, $AAAB
	.word $AAEA, $AFAA, $AABE, $FAAE, $EABE, $AAAE, $AAAA, $AAAE
	.word $AFEA, $AAAB, $BAAA, $AAAA, $BAEB, $AAAB, $BAFE, $BBAA
	.word $ABBE, $EAAB, $AAEA, $AEEA, $AAAA, $ABFA, $ABAA, $EBFA
	.word $EBAA, $BBAA, $EAEA, $AEEA, $AAAA, $AAAA, $BAEB, $AAAB
	.word $FAAA, $BBFA, $EABE, $ABEE, $BAFB, $AAAB, $ABAA, $BBFA
	.word $AEAE, $AABA, $EAAA, $ABEF, $AABA, $ABAB, $EEEA, $BFAA
	.word $AAEA, $AAAA, $AABA, $EEAB, $EBAA, $AAEB, $AEEA, $AAAA
	.word $AAAE, $AAAA, $AAAB, $AAAA, $AA2A, $2AA8, $AAA8, $AAA0
	.word $A2AA, $AAA8, $AA2A, $AAAA, $8288, $AAA2, $AA8A, $A2AA
	.word $82A2, $AAAA, $AAAA, $822A, $2AAA, $AAAA, $2A8A, $A8AA
	.word $A8A8, $20AA, $AAA2, $AAA8, $AAA0, $A82A, $A28A, $AAA2
	.word $8A28, $A8A2, $AAAA, $AAA2, $8AAA, $2AAA, $AAAA, $AAAA
	.word $AAAA, $AAA2, $A8AA, $8AAA, $AAA8, $A808, $A8A8, $AAAA
	.word $AAA2, $2A8A, $8AAA, $AAAA, $AA8A, $A8AA, $8AA0, $A88A
	.word $AAA8, $AA2A, $A8AA, $882A, $AA28, $8AAA, $AAAA, $AAAA
	.word $AA0A, $82AA, $A8AA, $AA0A, $AAAA, $BAAF, $AAAF, $EAAA
	.word $AAAF, $AAAB, $BAAA, $EAAA, $BAAE, $AAAA, $AFAA, $AABF
	.word $BEBF, $AEBA, $BAAA, $AAAA, $EAAA, $AAEA, $ABAB, $BAAB
	.word $EABA, $FEAA, $AAEA, $ABAA, $EEBB, $AAEE, $BAAA, $AAAB
	.word $ABBA, $AAAA, $BEAE, $AEAA, $AFAE, $EAAA, $ABEA, $AAEA
	.word $AABE, $ABEA, $ABAA, $AFAE, $BAEA, $AAAB, $AEBB, $AEEF
	.word $EEAA, $ABAA, $AAAA, $AAAE, $AAAA, $ABAB, $AABA, $EABA
	.word $BAAA, $AEAA, $EAAB, $ABAA, $AAAA, $ABAE, $BBBA, $BBFA
	.word $ABAB, $EAAA, $AAAA, $AAAA, $22AA, $AAA8, $AAAA, $AAA2
	.word $AAAA, $8AA2, $AAAA, $82AA, $A8AA, $AAA2, $8A0A, $AA8A
	.word $AA2A, $AAAA, $A8AA, $8A8A, $A8A8, $22A2, $8AAA, $AA2A
	.word $2AAA, $AA8A, $A228, $88A2, $A2A8, $AAAA, $0AAA, $A2AA
	.word $8A8A, $8AAA, $A8AA, $A2A2, $AAA8, $8828, $20A2, $A2A2
	.word $828A, $8A88, $0A8A, $A2AA, $AAA8, $8AAA, $220A, $82AA
	.word $AA22, $82AA, $A2AA, $A82A, $AA8A, $A2AA, $28AA, $AAAA
	.word $8AA2, $2AAA, $2A0A, $2AA0, $AAA2, $AA80, $22AA, $2A22
	.word $AAAA, $AA2A, $AAAA, $0AAA, $AAAA, $EAAA, $AAEA, $AAAA
	.word $AAEA, $AAAA, $BABA, $AAAA, $AEEA, $AEAA, $AAAA, $EEAA
	.word $EAAA, $AEAA, $BAAB, $ABAE, $EEAA, $AAAA, $AAAE, $AAAA
	.word $AAEA, $AAAE, $AAAE, $AAAE, $EAAA, $AAAA, $AAEA, $AAAA
	.word $AEBE, $AAAE, $EAEA, $BAEA, $AAEA, $AEEA, $EEBA, $AAAA
	.word $AAAA, $AAAE, $EEAA, $AAEA, $AAAA, $AAAA, $AAEA, $AAAA
	.word $EAEA, $AAAA, $ABAE, $AAAA, $AAAA, $EEEE, $AAAB, $AAAA
	.word $AAAA, $AAAA, $EAEA, $AEAA, $AAAE, $EAAA, $AAAE, $AAEA
	.word $AAAA, $AAAE, $AAAA, $EAAA, $AAAA, $80AA, $AA2A, $A8AA
	.word $AA22, $2288, $02AA, $AA22, $A2A2, $A2AA, $AA2A, $AAA0
	.word $AAA2, $A8AA, $2A22, $8AA8, $20AA, $AAAA, $2AAA, $AAAA
	.word $A2A8, $08AA, $AAAA, $8282, $AAAA, $AAA8, $A2AA, $AA8A
	.word $AA28, $AAA2, $AAAA, $AA2A, $8AA2, $AA8A, $88A2, $AA80
	.word $A2AA, $AAAA, $AA0A, $22A8, $8AA8, $AA2A, $A2AA, $80AA
	.word $2A02, $A82A, $0A2A, $AAA2, $2A22, $AA2A, $AAAA, $2A08
	.word $2AAA, $28A8, $A2AA, $A822, $A8A8, $AA2A, $82A0, $AA2A
	.word $AAA8, $AAAA, $A28A, $A2A2, $AEAA, $AABA, $AEEA, $AAEA
	.word $AAEA, $AAAA, $BAAA, $AEAE, $EAEA, $AAEA, $AAAE, $AAAA
	.word $AAAA, $AAEE, $AAAA, $AAAA, $AAEA, $AAEA, $AFAA, $AAAE
	.word $AAAA, $AAAA, $AAAA, $AAAA, $AAAA, $AEAA, $AAEA, $EAAE
	.word $EAEA, $AAFE, $AAEE, $AAEA, $EAAE, $AAAA, $AAEA, $AEBF
	.word $AAEA, $AAAA, $AAAA, $EAAA, $EAAA, $AEAA, $AAEA, $EEAE
	.word $AEEA, $AAAA, $AAAA, $AEAA, $AAEA, $AAAA, $AAAE, $AAAA
	.word $AAAA, $AAEA, $AAFE, $EAAA, $AAAA, $AAAA, $AEAE, $AAEA
	.word $AAFA, $AAEA, $AEAE, $AAAE, $8A8A, $AAAA, $A2AA, $2AA2
	.word $AA8A, $82AA, $A8A8, $88AA, $AA8A, $A222, $8A2A, $8A88
	.word $2AA2, $0AA2, $AA2A, $AAA0, $AAAA, $AA8A, $AAAA, $28AA
	.word $AAA2, $AAAA, $AAAA, $AAAA, $8082, $2AAA, $88AA, $AA2A
	.word $02AA, $AAAA, $2AA8, $AAAA, $8AAA, $022A, $AA88, $AAA2
	.word $A822, $A28A, $AA2A, $AA22, $2AA0, $AA8A, $A828, $8A80
	.word $2A8A, $882A, $AAAA, $A8AA, $AA22, $A82A, $2AA2, $8AAA
	.word $2A8A, $028A, $A80A, $AA2A, $A0AA, $A2AA, $AA2A, $A88A
	.word $A8AA, $88AA, $A88A, $88AA, $EABA, $ABAA, $AAAA, $EAEA
	.word $EAEA, $AEAA, $ABAA, $AAAA, $EABA, $BAAA, $AEAE, $EAAA
	.word $AAAE, $EAAA, $EAAA, $AAAA, $EEAA, $AEEE, $AAAA, $ABAE
	.word $AAEA, $BEAA, $AAEA, $AAAA, $EAAA, $AAAA, $EAAE, $AAAA
	.word $AABA, $AEAA, $AAAA, $AAAA, $AAEE, $AAEB, $AAAF, $AEAA
	.word $AABA, $AAAA, $AAEA, $AEAA, $BEAE, $AAAE, $AAAE, $EAAA
	.word $AAAA, $AEAA, $AAAA, $AAAA, $AAAA, $AEEE, $AAAA, $AAAA
	.word $AABE, $AAAA, $AAAA, $AAAA, $AAEA, $AAAE, $AAAA, $AEEA
	.word $ABAE, $BABA, $AAAA, $AAAA, $28A8, $AAAA, $AAAA, $8AA0
	.word $A28A, $A22A, $AAA2, $A8AA, $A02A, $A008, $AA82, $AAAA
	.word $AA88, $A8AA, $AAAA, $AA2A, $82AA, $82AA, $A0AA, $20A8
	.word $AA0A, $AAAA, $AA2A, $AAAA, $882A, $AAA2, $AA8A, $A2A2
	.word $A880, $A8AA, $AAA8, $A0AA, $AAAA, $80A8, $A8AA, $AAA2
	.word $AA8A, $AA8A, $AA8A, $A228, $8AAA, $2AAA, $A2AA, $AAAA
	.word $A8AA, $AA28, $AAA2, $20AA, $88AA, $2A28, $0AAA, $AA0A
	.word $A8AA, $2008, $8AAA, $A882, $AA82, $8AAA, $8A2A, $8280
	.word $AAA2, $88A2, $AAAA, $0AAA, $AAEE, $AAEF, $AAEA, $AAAA
	.word $AAAE, $AAAA, $AAEA, $EEAA, $AAAA, $EAEE, $AAAE, $AAAA
	.word $AAAF, $AAAB, $EAAE, $EBAA, $BAAB, $AFAA, $AAAE, $BAAA
	.word $EAAA, $EAAB, $ABAA, $AAAA, $AEAA, $AEEA, $ABAA, $AAEA
	.word $AAAE, $AEAE, $AAAA, $AAAA, $AAAA, $AABA, $AEAA, $AAAA
	.word $AAAE, $ABEA, $EAAA, $AEAA, $AAEA, $AEAB, $AEEA, $AEAA
	.word $EBEB, $AEAA, $BAEA, $AEEA, $AAAB, $AAAE, $AAEE, $BAAA
	.word $EEAB, $EBAA, $AAAE, $AEAA, $EABB, $AAAA, $AAAA, $BAAA
	.word $AEAE, $AEEA, $AAAA, $AAAA
