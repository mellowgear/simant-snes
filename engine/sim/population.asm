; engine/sim/population.asm -- population counts

; CountKinds: census. Histograms every live creature in all three tables by flags>>3
; (colony*16 + kind) into wKindCounts[32], plus the yellow ant, then falls through into
; SumBlackPopulation / SumRedPopulation. Game over (wEndFlags, task halt) when a queen dies.
; Out: wBlack*/wRed* group counts, wBlackQueens, wRedQueenAlive, wBlack/RedPopulation.
CountKinds:
        pha
        stz     a:ABS16(wBlackEggs)
        stz     a:ABS16(wRedEggs)
        ldx     #$0000
CountKinds_ClearLoop:  cpx     #$0040
        beq     CountKinds_ClearedCounts
        stz     a:ABS16(wKindCounts),x
        inx
        inx
        bra     CountKinds_ClearLoop
; surface table
CountKinds_ClearedCounts:  lda     a:ABS16(wSurfaceCount)
        sta     $01,s
CountKinds_SurfaceLoop:  lda     $01,s
        beq     CountKinds_SurfaceDone
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     CountKinds_NextSurface
        lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        inc     a:ABS16(wKindCounts),x
CountKinds_NextSurface:  bra     CountKinds_SurfaceLoop
; black nest table
CountKinds_SurfaceDone:  lda     a:ABS16(wBlackNestCount)
        sta     $01,s
CountKinds_BlackNestLoop:  lda     $01,s
        beq     CountKinds_BlackNestDone
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     CountKinds_NextBlackNest
        lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        inc     a:ABS16(wKindCounts),x
CountKinds_NextBlackNest:  bra     CountKinds_BlackNestLoop
; red nest table
CountKinds_BlackNestDone:  lda     a:ABS16(wRedNestCount)
        sta     $01,s
CountKinds_RedNestLoop:  lda     $01,s
        beq     CountKinds_RedNestDone
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     CountKinds_NextRedNest
        lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        inc     a:ABS16(wKindCounts),x
CountKinds_NextRedNest:  bra     CountKinds_RedNestLoop
; the yellow ant counts too, as its own colony and kind (not when possessing (?))
CountKinds_RedNestDone:  lda     z:SIMDP(wYellowPossessMode)
        bne     SumBlackPopulation
        lda     z:SIMDP(wYellowColony)
        bne     CountKinds_YellowIsRed
        lda     z:SIMDP(wYellowKind)
        bra     CountKinds_CountYellow
CountKinds_YellowIsRed:
        lda     z:SIMDP(wYellowKind)
        ora     #$0080
CountKinds_CountYellow:  lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        inc     a:ABS16(wKindCounts),x
; SumBlackPopulation: wKindCounts -> wBlackEggs (k0), wBlackWorkers (k1+k2+k3+k5),
; wBlackSoldiers (k6+k7+k9), wBlackMales (k4), wBlackFemales (k8).
SumBlackPopulation:  lda     a:ABS16(wKindCounts)
        sta     a:ABS16(wBlackEggs)
        lda     a:ABS16(wKindCounts+2)
        clc
        adc     a:ABS16(wKindCounts+4)
        clc
        adc     a:ABS16(wKindCounts+6)
        clc
        adc     a:ABS16(wKindCounts+$A)
        sta     a:ABS16(wBlackWorkers)
        lda     a:ABS16(wKindCounts+$C)
        clc
        adc     a:ABS16(wKindCounts+$E)
        clc
        adc     a:ABS16(wKindCounts+$12)
        sta     a:ABS16(wBlackSoldiers)
        lda     a:ABS16(wKindCounts+8)
        sta     a:ABS16(wBlackMales)
        lda     a:ABS16(wKindCounts+$10)
        sta     a:ABS16(wBlackFemales)
        ; black queen was alive and kind 12 is gone: set end flag $10 and halt the sim task forever
        lda     a:ABS16(wBlackQueens)
        beq     CountKinds_BlackQueenOK
        lda     a:ABS16(wKindCounts+$18)
        bne     CountKinds_BlackQueenOK
        lda     a:ABS16(wQueenDeathCheckSkip)
        bne     CountKinds_BlackQueenOK
        lda     a:ABS16(wKindCounts+$18)
        sta     a:ABS16(wBlackQueens)
        lda     z:SIMDP(wEndFlags)
        ora     #$0010
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
SumBlackPopulation_HaltBlackQueenDead:  sta     z:SIMDP(wSimTaskState)
        bra     SumBlackPopulation_HaltBlackQueenDead
; queen fine: red groups (kinds +16)
CountKinds_BlackQueenOK:  lda     a:ABS16(wKindCounts+$18)
        sta     a:ABS16(wBlackQueens)
        lda     a:ABS16(wKindCounts+$20)
        sta     a:ABS16(wRedEggs)
        lda     a:ABS16(wKindCounts+$22)
        clc
        adc     a:ABS16(wKindCounts+$24)
        clc
        adc     a:ABS16(wKindCounts+$26)
        clc
        adc     a:ABS16(wKindCounts+$2A)
        sta     a:ABS16(wRedWorkers)
        lda     a:ABS16(wKindCounts+$2C)
        clc
        adc     a:ABS16(wKindCounts+$2E)
        clc
        adc     a:ABS16(wKindCounts+$32)
        sta     a:ABS16(wRedSoldiers)
        lda     a:ABS16(wKindCounts+$28)
        sta     a:ABS16(wRedMales)
        lda     a:ABS16(wKindCounts+$30)
        sta     a:ABS16(wRedFemales)
        ; red queen was alive and her head is gone
        lda     a:ABS16(wRedQueenAlive)
        beq     SumRedPopulation
        lda     a:ABS16(wRedQueenHeadCount)
        bne     SumRedPopulation
        lda     a:ABS16(wQueenDeathCheckSkip)
        bne     SumRedPopulation
        ; scenario (GameMode 1): end flag $08, halt the sim task forever
        lda     z:SIMDP(wGameMode)
        cmp     #$0001
        bne     CountKinds_NotScenario
        lda     a:ABS16(wRedQueenHeadCount)
        sta     a:ABS16(wRedQueenAlive)
        lda     z:SIMDP(wEndFlags)
        ora     #$0008
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
SumBlackPopulation_HaltRedQueenDead:  sta     z:SIMDP(wSimTaskState)
        bra     SumBlackPopulation_HaltRedQueenDead
; other modes: "Red Queen destroyed" if the level had red ants
CountKinds_NotScenario:  lda     a:ABS16(wLevelRedAnts)
        beq     CountKinds_NoMessage
        lda     #MSG_RED_QUEEN_DESTROYED
        jsl     PostMessage
; Full Game: if red holds only one cell and we are in section (6,6), reseed red
; strength 20 in a random top-row cell x = 2-6 (?)
CountKinds_NoMessage:  lda     a:ABS16(wRedCells)
        cmp     #$0001
        bne     CountKinds_NotSection66
        lda     a:ABS16(wCurSectionX)
        cmp     #$0006
        bne     CountKinds_NotSection66
        lda     a:ABS16(wCurSectionY)
        cmp     #$0006
        bne     CountKinds_NotSection66
        lda     #$0005
        jsl     Rand
        adc     #$0002
        tax
        ldy     #$0000
        jsl     Index8x2
        lda     #$0014
        sta     a:ABS16(wRedStrengthGrid),x
; this section's red strength is zeroed
CountKinds_NotSection66:  ldx     a:ABS16(wCurSectionX)
        ldy     a:ABS16(wCurSectionY)
        jsl     Index8x2
        stz     a:ABS16(wRedStrengthGrid),x
; SumRedPopulation: wRedQueenAlive = head count; populations = sum of the five groups
; (eggs excluded). A red colony with no ants and no eggs has its energy zeroed.
SumRedPopulation:  lda     a:ABS16(wRedQueenHeadCount)
        sta     a:ABS16(wRedQueenAlive)
        stz     a:ABS16(wBlackPopulation)
        stz     a:ABS16(wRedPopulation)
        ldx     #$0002
SumRedPopulation_SumLoop:  cpx     #$000C
        beq     CountKinds_RedSumDone
        lda     a:ABS16(wBlackEggs),x
        clc
        adc     a:ABS16(wBlackPopulation)
        sta     a:ABS16(wBlackPopulation)
        lda     a:ABS16(wRedEggs),x
        clc
        adc     a:ABS16(wRedPopulation)
        sta     a:ABS16(wRedPopulation)
        inx
        inx
        bra     SumRedPopulation_SumLoop
CountKinds_RedSumDone:  lda     a:ABS16(wRedPopulation)
        clc
        adc     a:ABS16(wRedEggs)
        bne     CountKinds_Done
        stz     a:ABS16(wRedColonyEnergy)
; re-arm the queen-death checks
CountKinds_Done:  stz     a:ABS16(wQueenDeathCheckSkip)
        ply
        rtl
; CountPopulations: census (CountKinds) then the control-panel ratios (UpdateColonyStats).
CountPopulations:
        jsl     CountKinds
        jsl     UpdateColonyStats
        rtl
; UpdateColonyStats: refreshes the control-panel percentages from the census.
; Caste auto ($88 != 0): $7E/$80/$82/$84 = 100 * workers/soldiers/males/females / total.
; Behaviour auto (wBlackUseBehaviorTable): $8A/$8C/wNurseRatio = 100 * surface group
; forage/dig/nurse / their sum. Note the UI names $8A wDiggerRatio and $8C wForagerRatio,
; the reverse of the group names here; one of the two namings is wrong (?).
UpdateColonyStats:
        pha
        lda     $88
        bne     UpdateColonyStats_HaveAnts
        jmp     UpdateColonyStats_Ratios

; total = workers + soldiers + males + females
UpdateColonyStats_HaveAnts:  lda     a:ABS16(wBlackWorkers)
        clc
        adc     a:ABS16(wBlackSoldiers)
        clc
        adc     a:ABS16(wBlackMales)
        clc
        adc     a:ABS16(wBlackFemales)
        sta     $01,s
        ; each caste: 100 * count / total
        lda     a:ABS16(wBlackWorkers)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $7E
        lda     a:ABS16(wBlackSoldiers)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $80
        lda     a:ABS16(wBlackMales)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $82
        lda     a:ABS16(wBlackFemales)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $84
UpdateColonyStats_Ratios:  lda     z:SIMDP(wBlackUseBehaviorTable)
        bne     UpdateColonyStats_UseTable
        jmp     UpdateColonyStats_Done

; behaviour groups: 100 * group / (forage + dig + nurse)
UpdateColonyStats_UseTable:  lda     a:ABS16(wBlackGroupForage)
        clc
        adc     a:ABS16(wBlackGroupDig)
        clc
        adc     a:ABS16(wBlackGroupNurse)
        sta     $01,s
        lda     a:ABS16(wBlackGroupForage)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $8A
        lda     a:ABS16(wBlackGroupDig)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     $8C
        lda     a:ABS16(wBlackGroupNurse)
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     $01,s
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     z:SIMDP(wNurseRatio)
UpdateColonyStats_Done:  ply
        rtl
