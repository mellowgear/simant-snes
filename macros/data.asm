; Data macros (emit bytes).

; RGB r,g,b[, r,g,b ...]: up to four 15-bit CGRAM colours, 5 bits per channel (0-31).
.macro RGB r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4
	.word (r1) | (g1) << 5 | (b1) << 10
.ifnblank r2
	.word (r2) | (g2) << 5 | (b2) << 10
.endif
.ifnblank r3
	.word (r3) | (g3) << 5 | (b3) << 10
.endif
.ifnblank r4
	.word (r4) | (g4) << 5 | (b4) << 10
.endif
.endmacro

; ppu_init register, value: one entry of PpuInitTable (data/ppu_init.asm).
.macro ppu_init reg, value
	.word reg
	.byte value
.endmacro
