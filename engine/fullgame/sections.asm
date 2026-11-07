; engine/fullgame/sections.asm -- Full Game section simulation: strength grids $7FEA46/$EAC6

; Decays wFlownBlack/Red each call: flown -= max(1, flown/4) when > 0, then caps it at wNewColonies* and 50.
Yard_CapNewColonies:
        pha
        lda     a:ABS16(wFlownBlack)
        sta     $01,s
        beq     @cap_new
        bmi     @cap_new
        lda     a:ABS16(wFlownBlack)
        tay
        cmp     #$0004
        bcc     @small
        lda     a:ABS16(wFlownBlack)
        lsr     a
        lsr     a
        bra     @sub
@small:  lda     #$0001
@sub:  sta     $01,s
        tya
        sec
        sbc     $01,s
        sta     $01,s
@cap_new:  lda     a:ABS16(wNewColoniesBlack)
        cmp     $01,s
        beq     @max50
        bcc     @max50
        sta     $01,s
@max50:
        lda     #$0032
        cmp     $01,s
        bcs     Yard_CapNewColonies_StoreBlack
        sta     $01,s
Yard_CapNewColonies_StoreBlack:  lda     $01,s
      
        sta     a:ABS16(wFlownBlack)
        lda     a:ABS16(wFlownRed)
        sta     $01,s
        beq     Yard_CapNewColonies_RedCap
        bmi     Yard_CapNewColonies_RedCap
      
        lda     a:ABS16(wFlownRed)
        tay
        cmp     #$0004
        bcc     Yard_CapNewColonies_RedSmall
        lda     a:ABS16(wFlownRed)
        lsr     a
        lsr     a
        bra     Yard_CapNewColonies_RedSub
Yard_CapNewColonies_RedSmall:  lda     #$0001
Yard_CapNewColonies_RedSub:
        sta     $01,s
        tya
        sec
        sbc     $01,s
        sta     $01,s
Yard_CapNewColonies_RedCap:
        lda     a:ABS16(wNewColoniesRed)
        cmp     $01,s
        beq     Yard_CapNewColonies_RedMax50
        bcc     Yard_CapNewColonies_RedMax50
        sta     $01,s
Yard_CapNewColonies_RedMax50:  lda     #$0032
        cmp     $01,s
        bcs     @store_red
        sta     $01,s
@store_red:
        lda     $01,s
        sta     a:ABS16(wFlownRed)
        ply
        rtl
; Full Game background pass over the 7x7 yard, every 32nd wYardTickCounter tick (else only copies areas).
; Own section (wCurSectionX/Y) strength = live population capped at 250. Every other held section:
; black += pressure (or +1), red -= pressure (or +1), pressure = Yard_NeighbourPressure; <= 0 -> wiped,
; >= 250 -> capped and may Yard_SpreadColony (black 1/10, red 1/8). Then spends wNewColonies*.
; Outputs: wBlackCells/wRedCells (-> wBlackArea/wRedArea), wHouseCellCount, wBlack/RedSectionsWiped.
; Full Game end: no red cells (with wFullGameFlagEB4E) -> wEndFlags bit 3 (won); black < 2 cells and no
; queens/eggs/males/females -> bit 4 (lost). Either way it sets wSimTaskState=2 and spins until the task
; is switched away. Note: wSectionSimRed briefly holds the black strength in the own-section step.
Yard_SectionSim:
        lda     a:ABS16(wYardTickCounter)
        and     #$001F
        beq     Yard_SectionSim_Pass
      
        jmp     Yard_SectionSim_CopyAreas

; ----------------------------------------------------------------------------
; start of the 32-tick pass
Yard_SectionSim_Pass:
        lda     #$0001
      
        sta     a:ABS16(wYardSectionPassFlag)
        jsl     Yard_CapNewColonies
        stz     a:ABS16(wBlackCells)
      
        stz     a:ABS16(wRedCells)
        stz     a:ABS16(wHouseCellCount)
      
        lda     a:ABS16(wBlackPopulation)
        beq     @red_pop
        bmi     @red_pop
        inc     a:ABS16(wBlackCells)
@red_pop:
        lda     a:ABS16(wRedPopulation)
        beq     @strength
        bmi     @strength
        inc     a:ABS16(wRedCells)
@strength:
        lda     a:ABS16(wBlackPopulation)
        and     #$03FF
      
        sta     a:ABS16(wSectionSimRed)
        cmp     #$00FA
        beq     Yard_SectionSim_OwnSection
        bcc     Yard_SectionSim_OwnSection
        lda     #$00FA
        sta     a:ABS16(wSectionSimRed)
Yard_SectionSim_OwnSection:
        ldx     a:ABS16(wCurSectionX)
        ldy     a:ABS16(wCurSectionY)
      
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wSectionSimRed)
        sta     a:ABS16(wBlackStrengthGrid),x
      
        lda     a:ABS16(wRedPopulation)
        and     #$03FF
      
        sta     a:ABS16(wSectionSimRed)
        cmp     #$00FA
        beq     @store_red_strength
        bcc     @store_red_strength
        lda     #$00FA
        sta     a:ABS16(wSectionSimRed)
@store_red_strength:  sta     a:ABS16(wRedStrengthGrid),x
        stz     a:ABS16(wSectionSimCol)

; outer loop wSectionSimCol = x 0..6
Yard_SectionSim_ColLoop:  lda     a:ABS16(wSectionSimCol)
        cmp     #$0007
        bne     @row_start
        jmp     Yard_SectionSim_NewColonies

; ----------------------------------------------------------------------------
@row_start:  stz     a:ABS16(wSectionSimRow)

; inner loop wSectionSimRow = y 0..6
Yard_SectionSim_RowLoop:  lda     a:ABS16(wSectionSimRow)
        cmp     #$0007
        bne     @not_current
        jmp     Yard_SectionSim_NextCol

; ----------------------------------------------------------------------------
@not_current:  tay
        cmp     a:ABS16(wCurSectionY)
        bne     @other_section
        lda     a:ABS16(wSectionSimCol)
        cmp     a:ABS16(wCurSectionX)
        bne     @other_section
        jmp     Yard_SectionSim_NextRow

; ----------------------------------------------------------------------------
@other_section:  ldx     a:ABS16(wSectionSimCol)
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wBlackStrengthGrid),x
        sta     a:ABS16(wSectionSimBlack)
        lda     a:ABS16(wRedStrengthGrid),x
        sta     a:ABS16(wSectionSimRed)
        bne     Yard_SectionSim_HavePop
        lda     a:ABS16(wSectionSimBlack)
        bne     Yard_SectionSim_HavePop
      
        jmp     Yard_SectionSim_NextRow

; ----------------------------------------------------------------------------
Yard_SectionSim_HavePop:
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     @pressure
; held sections in columns 0-1, or column 3 rows 0-4, count as house cells (wHouseCellCount)
        lda     a:ABS16(wSectionSimCol)
        cmp     #$0002
        bcs     @house_cols
        inc     a:ABS16(wHouseCellCount)
        bra     @pressure
@house_cols:  cmp     #$0003
        bne     @pressure
        lda     a:ABS16(wSectionSimRow)
        cmp     #$0005
        bcs     @pressure
        inc     a:ABS16(wHouseCellCount)
; pressure > 0 favours black: black adds it, red subtracts it
@pressure:  ldx     a:ABS16(wSectionSimCol)
        ldy     a:ABS16(wSectionSimRow)
        jsl     Yard_NeighbourPressure
        sta     a:ABS16(wSectionSimPressure)
        lda     a:ABS16(wSectionSimBlack)
        beq     Yard_SectionSim_RedSection
        inc     a:ABS16(wBlackCells)
      
        lda     a:ABS16(wSectionSimPressure)
        beq     Yard_SectionSim_BlackNoPressure
        clc
      
        adc     a:ABS16(wSectionSimBlack)
        sta     a:ABS16(wSectionSimBlack)
        bra     Yard_SectionSim_BlackUpdate
Yard_SectionSim_BlackNoPressure:
        inc     a:ABS16(wSectionSimBlack)
Yard_SectionSim_BlackUpdate:
        ldx     a:ABS16(wSectionSimCol)
      
        ldy     a:ABS16(wSectionSimRow)
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wSectionSimBlack)
        beq     Yard_SectionSim_BlackWiped
        bpl     Yard_SectionSim_BlackOk
Yard_SectionSim_BlackWiped:
        inc     a:ABS16(wBlackSectionsWiped)
        stz     a:ABS16(wBlackStrengthGrid),x
        bra     Yard_SectionSim_RedSection
Yard_SectionSim_BlackOk:  cmp     #$00FA
        bcs     @black_full
        sta     a:ABS16(wBlackStrengthGrid),x
        bra     Yard_SectionSim_RedSection
@black_full:  lda     #$00FA
        sta     a:ABS16(wBlackStrengthGrid),x
        lda     #$000A
        jsl     ::Bank02::Rand
        bne     Yard_SectionSim_RedSection
        ldx     a:ABS16(wSectionSimCol)
        ldy     a:ABS16(wSectionSimRow)
        lda     #$0000
        jsl     Yard_SpreadColony
Yard_SectionSim_RedSection:  lda     a:ABS16(wSectionSimRed)
        beq     Yard_SectionSim_NextRow
        inc     a:ABS16(wRedCells)
        lda     a:ABS16(wSectionSimPressure)
        beq     Yard_SectionSim_RedNoPressure
        lda     a:ABS16(wSectionSimRed)
        sec
        sbc     a:ABS16(wSectionSimPressure)
      
        sta     a:ABS16(wSectionSimRed)
        bra     Yard_SectionSim_RedUpdate
Yard_SectionSim_RedNoPressure:  inc     a:ABS16(wSectionSimRed)
Yard_SectionSim_RedUpdate:
        ldx     a:ABS16(wSectionSimCol)
        ldy     a:ABS16(wSectionSimRow)
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wSectionSimRed)
        beq     @red_wiped
        bpl     @red_ok
; red wiped at its home corner (6,6): reseeds red at a random (2..5, 0) with strength 20
@red_wiped:  inc     a:ABS16(wRedSectionsWiped)
        stz     a:ABS16(wRedStrengthGrid),x
        lda     a:ABS16(wSectionSimCol)
        cmp     #$0006
        bne     Yard_SectionSim_NextRow
        lda     a:ABS16(wSectionSimRow)
        cmp     #$0006
        bne     Yard_SectionSim_NextRow
        lda     #$0004
        jsl     ::Bank02::Rand
        adc     #$0002
        tax
        ldy     #$0000
        jsl     ::Bank02::Index8x2
        lda     #$0014
        sta     a:ABS16(wRedStrengthGrid),x
        bra     Yard_SectionSim_NextRow
@red_ok:  cmp     #$00FA
        bcs     @red_full
        sta     a:ABS16(wRedStrengthGrid),x
        bra     Yard_SectionSim_NextRow
@red_full:  lda     #$00FA
        sta     a:ABS16(wRedStrengthGrid),x
        lda     f:$0100
        lsr     a
        and     #$0007
        bne     Yard_SectionSim_NextRow
        ldx     a:ABS16(wSectionSimCol)
        ldy     a:ABS16(wSectionSimRow)
        lda     #$0001
        jsl     Yard_SpreadColony
Yard_SectionSim_NextRow:  inc     a:ABS16(wSectionSimRow)
        jmp     Yard_SectionSim_RowLoop

; ----------------------------------------------------------------------------
Yard_SectionSim_NextCol:  inc     a:ABS16(wSectionSimCol)
        jmp     Yard_SectionSim_ColLoop

; ----------------------------------------------------------------------------
Yard_SectionSim_NewColonies:  lda     a:ABS16(wYardBlackSpreadOn)
        beq     @red_colonies
        inc     a:ABS16(wBlackSpreadTimer)
        lda     #$0008
        jsl     ::Bank02::Rand
        cmp     a:ABS16(wBlackSpreadTimer)
        bcs     @red_colonies
        stz     a:ABS16(wBlackSpreadTimer)
@black_new_loop:  lda     a:ABS16(wNewColoniesBlack)
        beq     @red_colonies
        bmi     @red_colonies
        ldx     a:ABS16(wCurSectionX)
        ldy     a:ABS16(wCurSectionY)
        lda     #$0000
        jsl     Yard_SpreadColony
        dec     a:ABS16(wNewColoniesBlack)
        bra     @black_new_loop
@red_colonies:  inc     a:ABS16(wRedSpreadTimer)
        lda     #$0008
        jsl     ::Bank02::Rand
        adc     #$000A
        cmp     a:ABS16(wRedSpreadTimer)
        bcs     @end_check
        stz     a:ABS16(wRedSpreadTimer)
@red_new_loop:  lda     a:ABS16(wNewColoniesRed)
        beq     @end_check
        bmi     @end_check
        ldx     a:ABS16(wCurSectionX)
        ldy     a:ABS16(wCurSectionY)
        lda     #$0001
        jsl     Yard_SpreadColony
        dec     a:ABS16(wNewColoniesRed)
        bra     @red_new_loop
@end_check:  lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        beq     @gm2
        jmp     Yard_SectionSim_CopyAreas

; ----------------------------------------------------------------------------
; the first test is dead (every branch reaches @store_cells), and wYardSectionCellsLast is written
; twice so it ends up holding the red count
@gm2:  lda     a:ABS16(wRedCells)
        bne     @store_cells
        lda     a:ABS16(wYardRedWipeCheck)
        beq     @store_cells
        lda     a:ABS16(wFullGameFlagEB4E)
        beq     @store_cells
@store_cells:  lda     a:ABS16(wBlackCells)
        sta     a:ABS16(wYardSectionCellsLast)
        lda     a:ABS16(wRedCells)
        sta     a:ABS16(wYardSectionCellsLast)
        lda     a:ABS16(wFullGameFlagEB4E)
        beq     @check_black_lost
        lda     a:ABS16(wRedCells)
        bne     @check_black_lost
        lda     a:ABS16(wBlackCells)
        sta     z:SIMDP(wBlackArea)
        lda     a:ABS16(wRedCells)
        sta     z:SIMDP(wRedArea)
        lda     z:SIMDP(wEndFlags)
        ora     #$0008
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@hang_won:  sta     z:SIMDP(wSimTaskState)
        bra     @hang_won
        bra     Yard_SectionSim_CopyAreas
@check_black_lost:  lda     a:ABS16(wBlackCells)
        cmp     #$0002
        bcs     Yard_SectionSim_CopyAreas
        lda     a:ABS16(wBlackQueens)
        bne     Yard_SectionSim_CopyAreas
        lda     a:ABS16(wBlackEggs)
        bne     Yard_SectionSim_CopyAreas
        lda     a:ABS16(wBlackMales)
        bne     Yard_SectionSim_CopyAreas
        lda     a:ABS16(wBlackFemales)
        bne     Yard_SectionSim_CopyAreas
        lda     a:ABS16(wBlackCells)
        sta     z:SIMDP(wBlackArea)
        lda     a:ABS16(wRedCells)
        sta     z:SIMDP(wRedArea)
        lda     z:SIMDP(wEndFlags)
        ora     #$0010
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@hang_lost:  sta     z:SIMDP(wSimTaskState)
        bra     @hang_lost

; wBlackArea/wRedArea = cell counts
Yard_SectionSim_CopyAreas:  lda     a:ABS16(wBlackCells)
        sta     z:SIMDP(wBlackArea)
        lda     a:ABS16(wRedCells)
        sta     z:SIMDP(wRedArea)
        rtl
; X,Y = section: returns A = +3 per black-held and -3 per red-held section among the 4 neighbours
; and itself (the table lists the centre twice, so it counts double).
Yard_NeighbourPressure:
        phx
        phy
        pha
        pha
        lda     #$0000
        sta     $03,s
        lda     #$0000
        sta     $01,s
@loop:  lda     $01,s
        cmp     #$0006
        beq     @done
        asl     a
        tax
        lda     f:Yard_NeighbourDY,x
        clc
        adc     $05,s
        tay
        lda     f:Yard_NeighbourDX,x
        clc
        adc     $07,s
        tax
        cpx     #$0000
        bmi     @next
        cpy     #$0000
        bmi     @next
        cpx     #$0007
        bcs     @next
        cpy     #$0007
        bcs     @next
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wBlackStrengthGrid),x
        beq     @red
        lda     $03,s
        clc
        adc     #$0003
        sta     $03,s
@red:  lda     a:ABS16(wRedStrengthGrid),x
        beq     @next
        lda     $03,s
        sec
        sbc     #$0003
        sta     $03,s
@next:  lda     $01,s
        inc     a
        sta     $01,s
        bra     @loop
@done:  lda     $03,s
        ply
        ply
        ply
        ply
        rtl

; data (6 words): 0,1,0,-1,0,0
Yard_NeighbourDX:
        .word   $0000, $0001, $0000, $FFFF, $0000, $0000

; data (6 words): -1,0,1,0,0,0
Yard_NeighbourDY:
        .word   $FFFF, $0000, $0001, $0000, $0000, $0000
; A = colony (0 black), X,Y = section: adds 1 strength to a random section within Rand_Signed(2) (clamped 0-6),
; not the source; counts wBlack/RedSectionsColonized when it was empty.
Yard_SpreadColony:
        sta     a:ABS16(wSpreadColonyColony)
        stx     a:ABS16(wSpreadColonySrcX)
        sty     a:ABS16(wSpreadColonySrcY)
        lda     #$0002
        jsl     ::Bank02::Rand_Signed
        adc     a:ABS16(wSpreadColonySrcX)
        sta     a:ABS16(wSpreadColonyDstX)
        cmp     #$0000
        bpl     Yard_SpreadColony_XHi
      
        stz     a:ABS16(wSpreadColonyDstX)
        bra     Yard_SpreadColony_YCalc
Yard_SpreadColony_XHi:
        cmp     #$0006
        beq     Yard_SpreadColony_YCalc
        bcc     Yard_SpreadColony_YCalc
        lda     #$0006
        sta     a:ABS16(wSpreadColonyDstX)
Yard_SpreadColony_YCalc:  lda     #$0002
        jsl     ::Bank02::Rand_Signed
        adc     a:ABS16(wSpreadColonySrcY)
        sta     a:ABS16(wSpreadColonyDstY)
        cmp     #$0000
        bpl     @y_hi
        stz     a:ABS16(wSpreadColonyDstY)
        bra     @differs
@y_hi:  cmp     #$0006
        beq     @differs
        bcc     @differs
        lda     #$0006
        sta     a:ABS16(wSpreadColonyDstY)
@differs:  lda     a:ABS16(wSpreadColonyDstX)
        cmp     a:ABS16(wSpreadColonySrcX)
        bne     @place
        lda     a:ABS16(wSpreadColonyDstY)
        cmp     a:ABS16(wSpreadColonySrcY)
        beq     Yard_SpreadColony_Done
@place:  ldx     a:ABS16(wSpreadColonyDstX)
        ldy     a:ABS16(wSpreadColonyDstY)
        jsl     ::Bank02::Index8x2
      
        lda     a:ABS16(wSpreadColonyColony)
        beq     Yard_SpreadColony_Black
        lda     a:ABS16(wRedStrengthGrid),x
        bne     Yard_SpreadColony_IncRed
      
        inc     a:ABS16(wRedSectionsColonized)
Yard_SpreadColony_IncRed:
        inc     a:ABS16(wRedStrengthGrid),x
        bra     Yard_SpreadColony_Done
Yard_SpreadColony_Black:
        lda     a:ABS16(wBlackStrengthGrid),x
        bne     @inc_black
        inc     a:ABS16(wBlackSectionsColonized)
@inc_black:
        inc     a:ABS16(wBlackStrengthGrid),x
Yard_SpreadColony_Done:  rtl

; data (6 words): 2,2,-2,-2,0,0 per wHumanDir
HumanStepDX:
        .word   $0002, $0002, $FFFE, $FFFE, $0000, $0000

; data (6 words): -2,0,2,0,0,0 per wHumanDir
HumanStepDY:
        .word   $FFFE, $0000, $0002, $0000, $0000, $0000

; data (4 words): $60,$90,$C0,$90 walk cycle (wYardTickCounter&3)
HumanWalkFrame:
        .word   $0060, $0090, $00C0, $0090

; data (words per wHumanDir): $06,$00,$03,$00,$69,$6C (frame base)
HumanDirFrame:
        .word   $0006, $0000, $0003, $0000, $0069, $006C, $0000, $0000

; Unreferenced: 10 words (i+2)/3 = 0,1,1,1,2,2,2,3,3,3.
UnusedDivBy3Table:
        .word   $0000, $0001, $0001, $0001, $0002, $0002, $0002, $0003, $0003, $0003
; Scripted mower path data for Mower_FollowScript. Stats/reset code follows.
MowerScriptPath:
        .word   $0060, $0070, $0140, $0018
        .word   $005C, $0070, $0180, $0018
        .word   $0058, $0070, $0140, $0018
        .word   $0054, $0070, $0100, $0018
        .word   $0052, $0070, $0140, $0018
        .word   $004E, $006C, $0144, $0018
        .word   $0050, $006A, $0184, $0018
        .word   $0052, $0068, $0144, $0018
        .word   $0054, $0065, $0104, $0018
        .word   $0056, $0063, $0144, $0018
        .word   $0058, $0061, $0184, $0018
        .word   $005A, $005F, $0144, $0018
        .word   $005C, $005D, $0104, $0010
        .word   $0060, $0059, $0184, $0010
        .word   $0064, $0055, $0144, $0010
        .word   $0068, $0051, $0100, $0010
        .word   $0064, $0051, $0140, $0010
        .word   $0060, $0051, $0180, $0010
        .word   $005C, $0051, $0140, $0010
        .word   $0058, $0051, $0100, $0010
        .word   $0054, $0051, $0140, $0010
        .word   $0050, $0051, $0180, $0010
        .word   $004C, $0051, $0102, $0010
        .word   $0048, $0055, $0142, $0010
        .word   $0044, $0059, $0182, $0010
        .word   $0040, $005D, $0142, $0010
        .word   $003C, $0061, $0102, $0010
        .word   $0038, $0065, $0142, $0010
        .word   $0034, $0069, $0182, $0010
        .word   $0030, $006D, $0142, $0010
        .word   $002C, $0071, $0142, $0010
        .word   $002C, $0075, $0100, $0010
        .word   $0028, $0075, $0140, $0010
        .word   $0024, $0075, $010C, $0010
        .word   $0020, $0075, $010C, $0010
        .word   $0020, $0075, $014C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $018C, $0010
        .word   $0020, $0075, $014C, $0010
        .word   $0020, $0075, $010C, $0010
        .word   $0024, $0075, $0180, $0030
        .word   $0028, $0075, $0140, $0030
        .word   $002C, $0075, $0100, $0030
        .word   $002C, $0071, $0104, $0010
        .word   $0030, $006D, $0144, $0010
        .word   $0034, $0069, $0184, $0010
        .word   $0038, $0065, $0144, $0010
        .word   $003C, $0061, $0104, $0010
        .word   $0040, $005D, $0144, $0010
        .word   $0044, $0059, $0184, $0010
        .word   $0048, $0055, $0144, $0010
        .word   $004C, $0051, $0104, $0010
        .word   $0050, $004D, $0144, $0010
        .word   $0054, $0049, $0184, $0010
        .word   $0058, $0045, $0144, $0010
        .word   $005C, $0041, $0104, $0010
        .word   $0060, $003D, $0144, $0010
        .word   $0064, $003B, $0184, $0010
        .word   $0068, $003B, $0144, $0010
        .word   $006C, $003B, $0100, $0030
        .word   $0070, $003B, $0140, $0030
        .word   $0073, $003B, $0180, $0030
        .word   $0076, $003D, $002A, $0010
        .word   $0076, $003D, $002C, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002E, $0010
        .word   $0076, $003D, $002C, $0010
        .word   $0076, $003D, $002A, $0010
        .word   $0072, $003D, $0182, $0010
        .word   $0070, $003F, $0142, $0010
        .word   $006E, $0041, $0180, $0030
        .word   $0072, $0041, $0140, $0030
        .word   $0076, $0041, $0100, $0030
        .word   $0078, $0041, $0182, $0010
        .word   $0074, $0045, $0142, $0010
        .word   $0070, $0049, $0102, $0010
        .word   $006C, $004D, $0142, $0010
        .word   $0068, $0051, $0182, $0010
        .word   $0064, $0055, $0142, $0010
        .word   $0060, $0059, $0102, $0010
        .word   $005C, $005D, $0142, $0018
        .word   $005A, $005F, $0182, $0018
        .word   $0058, $0061, $0142, $0018
        .word   $0056, $0063, $0102, $0018
        .word   $0054, $0065, $0142, $0018
        .word   $0052, $0068, $0182, $0018
        .word   $0050, $006A, $0142, $0018
        .word   $004C, $006C, $0102, $0018
        .word   $0048, $0070, $0142, $0018
        .word   $004C, $0070, $0100, $0038
        .word   $0050, $0070, $0140, $0038
        .word   $0054, $0070, $0180, $0038
        .word   $0058, $0070, $0140, $0038
        .word   $005C, $0070, $0100, $0038
        .word   $0060, $0070, $0140, $0038
        .word   $0064, $0070, $0180, $0038
        .word   $0068, $0070, $0140, $8038
