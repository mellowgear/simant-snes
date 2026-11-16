; engine/yellow_ant/fight.asm -- yellow ant fights ($03:C559)

; A = opponent layer (1 surface, 2 black nest, 3 red nest), X = its slot: clears the opponent's cell,
; FightOddsIndex(yellow kind, opponent flags) sets wYellowWinChance, plays the fight cloud; the yellow wins
; if Rand(100) < wYellowWinChance (wRedKilled, wStatRedKilled++), else wBlackKilled++ and YA_Die(0).
; Kill counters assume the yellow is black and the opponent red.
FightYellowAnt:
        sta     a:ABS16(wFightYAArgTable)
        stx     a:ABS16(wFightYAArgSlot)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  lda     #$C000
        sta     a:ABS16(wFightYAXTable)
        lda     #$C3E8
        sta     a:ABS16(wFightYAYTable)
        lda     #$CBB8
        sta     a:ABS16(wFightYAFlagsTable)
        bra     @tables_set
@not_surface:  cmp     #$0002
        bne     @red_nest
        lda     #$D388
        sta     a:ABS16(wFightYAXTable)
        lda     #$D57C
        sta     a:ABS16(wFightYAYTable)
        lda     #$D964
        sta     a:ABS16(wFightYAFlagsTable)
        bra     @tables_set
@red_nest:  lda     #$DD4C
        sta     a:ABS16(wFightYAXTable)
        lda     #$DF40
        sta     a:ABS16(wFightYAYTable)
        lda     #$E328
        sta     a:ABS16(wFightYAFlagsTable)
@tables_set:  lda     a:ABS16(wFightYAArgTable)
        sta     a:ABS16(wCellClearLayer)
        lda     a:ABS16(wFightYAXTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellClearX)
        lda     a:ABS16(wFightYAYTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellClearY)
        lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellClearMarker)
        jsl     Cell_ClearOccupantIfMatch
        lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        tax
        lda     z:SIMDP(wYellowKind)
        jsl     ::Bank02::FightOddsIndex
        lda     #$0026
        jsl     JmpPlaySfx3Long
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYADeathAnimArgLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYADeathAnimArgX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYADeathAnimArgY)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYADeathAnimArgHeading)
        lda     #$0070
        sta     a:ABS16(wYADeathAnimArgSprite)
        stz     a:ABS16(wYADeathAnimArgCause)
        jsl     YA_PlayDeathAnim
        lda     #$0064
        jsl     ::Bank02::Rand
        cmp     z:SIMDP(wYellowWinChance)
        bcs     @yellow_loses
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wFightYAWinnerKind)
        inc     a:ABS16(wRedKilled)
        inc     a:ABS16(wStatRedKilled)
        bne     @win_done
        inc     a:ABS16(wStatRedKilled+2)
@win_done:  bra     @compare_kind
@yellow_loses:  lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wFightYAWinnerKind)
        inc     a:ABS16(wBlackKilled)
        inc     a:ABS16(wStatBlackKilled)
        bne     @compare_kind
        inc     a:ABS16(wStatBlackKilled+2)
; outcome is decided by "winner's kind == yellow kind". wYellowKind has no colony bit, so a red-side
; yellow losing to a black ant of the same kind facing north (flags = kind<<3) counts as a win (bug)
@compare_kind:  lda     a:ABS16(wFightYAWinnerKind)
        cmp     z:SIMDP(wYellowKind)
        beq     FightYellowAnt_YellowWon
        jmp     FightYellowAnt_YellowLost

; ----------------------------------------------------------------------------
; tail of FightYellowAnt when the yellow ant wins: redraws it (YA_SetOccupancyAndPos), plays the kill via PlaceCorpse for the loser, clears the loser's slot flags, repositions (YA_SetPos) in nest mode
FightYellowAnt_YellowWon:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYASetOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYASetOccY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        lda     a:ABS16(wFightYAArgTable)
        cmp     #$0001
        beq     @loser_surface
        bcs     @clear_loser
@loser_surface:  lda     a:ABS16(wFightYAXTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        pha
        lda     a:ABS16(wFightYAYTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        pha
        lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        and     #$0080
        ply
        plx
        jsl     ::Bank02::PlaceCorpse
@clear_loser:  lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        sep     #$20
        .a8
        lda     #$00
        sta     a:$00,x
        rep     #$20
        .a16
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0003
        beq     @reset_pos
        jmp     FightYellowAnt_Done

; ----------------------------------------------------------------------------
@reset_pos:  lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wFindObjectLayer)
        bne     FightYellowAnt_Done
        lda     a:ABS16(wFightYAArgSlot)
        cmp     z:SIMDP(wFoundObjectIndex)
        bne     FightYellowAnt_Done
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowLayer)
        jsl     YA_SetPos
        bra     FightYellowAnt_Done

; tail of FightYellowAnt when the yellow ant loses: fills the F00B.. parameter block, calls Cell_SetOccupancy, drops a corpse for table<=1, then YA_Die(0)
FightYellowAnt_YellowLost:  lda     a:ABS16(wFightYAArgTable)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wFightYAXTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wFightYAYTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wFightYAFlagsTable)
        clc
        adc     a:ABS16(wFightYAArgSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCellSetX)
        jsl     Cell_SetOccupancy
        lda     a:ABS16(wFightYAArgTable)
        beq     @place_corpse
        bcs     @die
@place_corpse:  ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowColony)
        jsl     ::Bank02::PlaceCorpse
@die:  lda     #DEATH_BATTLE
        jsl     YA_Die

; shared rtl of FightYellowAnt
FightYellowAnt_Done:  rtl
