; macros/ram.asm -- operand helpers for RAM equates (emit no bytes).
; The sim banks $02/$03 run with D=$0200 and DBR=$7F, so a 24-bit RAM equate has to be
; reduced to the operand the original instruction used:
;   lda z:SIMDP(wYellowX)     ; A5 46       (wYellowX = $7E0246, D=$0200)
;   lda a:ABS16(wYellowEnergy); AD 40 E9    (wYellowEnergy = $7FE940, DBR=$7F)
;   lda f:wYellowEnergy       ; AF 40 E9 7F (long)
;   lda z:DP0(wSimSpeed)      ; A5 16       (D=$0000)

.define SIMDP(addr) <((addr) - $7E0200)
.define DP0(addr)   <((addr) - $7E0000)
.define ABS16(addr) .loword(addr)
; note: no outer parentheses (ca65 would parse a leading '(' as indirect)

; The UI/display thread and the NMI run with D=$0100: a direct-page $60 in bank $00 means $7E0160.
.define UIDP(addr) <((addr) - $7E0100)
; Long operand into bank $00's mirror of low WRAM ($00:0000-$1FFF = $7E:0000-$1FFF), as the
; original code does: lda f:LOWRAM(wFrameCounter) assembles to AF 00 01 00.
.define LOWRAM(addr) .loword(addr)
; The sound loader in bank $08 runs with D = the caller's X = $0A00 (wSoundDirImage).
.define SNDDP(addr) <((addr) - $7E0A00)
