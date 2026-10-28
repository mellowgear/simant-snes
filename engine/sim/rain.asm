; engine/sim/rain.asm -- rain

; Rain, every tick while raining: moves the live drops in $7F:EC2C.
Rain_Tick:
        lda     a:ABS16(wRainActive)
        bne     Rain_Tick_Raining
        jmp     Rain_Tick_NotRaining

Rain_Tick_Raining:  lda     #$0032
        jsl     Rand
        bne     Rain_Tick_StartDrops
Rain_Tick_StartDrops:  lda     #$0001
        sta     a:ABS16(wRainTickTemp0)
        lda     #$000A
        jsl     Rand
        bne     Rain_Tick_StartLoop
        lda     a:ABS16(wRainDropCount)
        cmp     #$0004
        beq     Rain_Tick_StartLoop
        bcc     Rain_Tick_StartLoop
        dec     a:ABS16(wRainDropCount)
        lda     a:ABS16(wRainDropCount)
        jsl     Nest_FloodRow
Rain_Tick_StartLoop:  lda     #$0000
        sta     a:ABS16(wRainTickTemp1)
Rain_Tick_Loop:  lda     a:ABS16(wRainTickTemp1)
        cmp     #$0064
        beq     Rain_Tick_RainingDone
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRainDrops),x
        rep     #$20
        .a16
        sta     a:ABS16(wRainTickTemp2)
        cmp     #$0074
        bcc     Rain_Tick_NotSplashing
        cmp     #$0077
        bcs     Rain_Tick_NotSplashing
        sep     #$20
        .a8
        inc     a:ABS16(wRainDrops),x
        rep     #$20
        .a16
        bra     Rain_Tick_Advance
Rain_Tick_NotSplashing:  cmp     #$0077
        bne     Rain_Tick_NextDrop
        sep     #$20
        .a8
        stz     a:ABS16(wRainDrops),x
        rep     #$20
Rain_Tick_NextDrop:  .a16
        lda     a:ABS16(wRainTickTemp1)
        jsl     Rain_DropAgain
Rain_Tick_Advance:  inc     a:ABS16(wRainTickTemp1)
        bra     Rain_Tick_Loop
Rain_Tick_RainingDone:  jmp     Rain_Tick_Done

Rain_Tick_NotRaining:  lda     a:ABS16(wRainTickTemp0)
        cmp     #$0001
        bne     Rain_Tick_MaybeFlood
        stz     a:ABS16(wRainTickTemp0)
        lda     #$0000
        sta     a:ABS16(wRainTickTemp1)
Rain_Tick_DrainLoop:  lda     a:ABS16(wRainTickTemp1)
        cmp     #$0064
        beq     Rain_Tick_MaybeFlood
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wRainDrops),x
        rep     #$20
        .a16
        sta     a:ABS16(wRainTickTemp2)
        cmp     #$0074
        bcc     Rain_Tick_DrainNext
        cmp     #$0077
        beq     Rain_Tick_LastStage
        bcs     Rain_Tick_DrainNext
Rain_Tick_LastStage:  cmp     #$0077
        bne     Rain_Tick_Drop
        sep     #$20
        .a8
        stz     a:ABS16(wRainDrops),x
        rep     #$20
Rain_Tick_Drop:  .a16
        lda     a:ABS16(wRainTickTemp1)
        jsl     Rain_DropAgain
Rain_Tick_DrainNext:  inc     a:ABS16(wRainTickTemp1)
        bra     Rain_Tick_DrainLoop
Rain_Tick_MaybeFlood:  lda     a:ABS16(wRainDropCount)
        cmp     #$0040
        bcs     Rain_Tick_Done
        lda     #$0005
        jsl     Rand
        bne     Rain_Tick_Done
        lda     a:ABS16(wRainDropCount)
        jsl     Nest_DrainRow
        inc     a:ABS16(wRainDropCount)
Rain_Tick_Done:  rtl
; Re-drops one rain drop at a random tile (x<128, y<64); on terrain < $22 the 2x2 scent cell
; loses 20.
Rain_DropAgain:
        pha
        pha
        pha
        tax
        lda     #$0080
        jsl     Rand
        sta     $03,s
        lda     #$0040
        jsl     Rand
        sta     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wRainDropY),x
        rep     #$20
        .a16
        tay
        lda     $03,s
        sep     #$20
        .a8
        sta     a:ABS16(wRainDropX),x
        rep     #$20
        .a16
        tax
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0022
        bcs     Rain_DropAgain_Done
        lda     $05,s
        tax
        sep     #$20
        .a8
        lda     #$74
        sta     a:ABS16(wRainDrops),x
        rep     #$20
        .a16
        lda     $05,s
        jsr     QueueSplashSprite
        lda     $03,s
        lsr     a
        sta     $03,s
        tax
        lda     $01,s
        lsr     a
        sta     $01,s
        tay
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestScent),x
        cmp     #$14
        bcc     Rain_DropAgain_BlackScentGone
        sec
        sbc     #$14
        bra     Rain_DropAgain_SetBlackScent
Rain_DropAgain_BlackScentGone:  lda     #$00
Rain_DropAgain_SetBlackScent:  sta     a:ABS16(wBlackNestScent),x
        stz     a:ABS16(wBlackTrailScent),x
        lda     a:ABS16(wRedNestScent),x
        cmp     #$14
        bcc     Rain_DropAgain_RedScentGone
        sec
        sbc     #$14
        bra     Rain_DropAgain_SetRedScent
Rain_DropAgain_RedScentGone:  lda     #$00
Rain_DropAgain_SetRedScent:  sta     a:ABS16(wRedNestScent),x
        stz     a:ABS16(wRedTrailScent),x
        rep     #$20
Rain_DropAgain_Done:  .a16
        ply
        ply
        ply
        rtl
Rain_Drop100:
        lda     #$0000
Rain_Drop100_Loop:  cmp     #$0064
        beq     Rain_Drop100_Done
        pha
        jsl     Rain_DropAgain
        pla
        inc     a
        bra     Rain_Drop100_Loop
Rain_Drop100_Done:  rtl
; A = row: drowns that row's creatures in both nests (NestB/NestC_DrownRow) and floods the row in both:
; tunnel (< $20) -> $4E water, solid -> +$2F. The per-cell ldx/ldy/lda #2/#3 set up a call that is not made.
Nest_FloodRow:
        sta     a:ABS16(wRainDropAgainTemp0)
        jsl     NestB_DrownRow
        lda     a:ABS16(wRainDropAgainTemp0)
        jsl     NestC_DrownRow
        lda     #$0000
        sta     a:ABS16(wRainDropAgainTemp1)
Nest_FloodRow_Loop:  lda     a:ABS16(wRainDropAgainTemp1)
        cmp     #$0040
        beq     Nest_FloodRow_Done
        tax
        ldy     a:ABS16(wRainDropAgainTemp0)
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$20
        bcs     Nest_FloodRow_BlackSolid
        lda     #$4E
        bra     Nest_FloodRow_SetBlack
Nest_FloodRow_BlackSolid:  clc
        adc     #$2F
Nest_FloodRow_SetBlack:  sta     a:ABS16(wBlackNestTerrain),x
        lda     a:ABS16(wRedNestTerrain),x
        cmp     #$20
        bcs     Nest_FloodRow_RedSolid
        lda     #$4E
        bra     Nest_FloodRow_SetRed
Nest_FloodRow_RedSolid:  clc
        adc     #$2F
Nest_FloodRow_SetRed:  sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        ldx     a:ABS16(wRainDropAgainTemp1)
        ldy     a:ABS16(wRainDropAgainTemp0)
        lda     #$0002
        ldx     a:ABS16(wRainDropAgainTemp1)
        ldy     a:ABS16(wRainDropAgainTemp0)
        lda     #$0003
        inc     a:ABS16(wRainDropAgainTemp1)
        bra     Nest_FloodRow_Loop
Nest_FloodRow_Done:  rtl
; A = row: undoes Nest_FloodRow in both nests: $4E -> random tunnel 0-7, other cells -$2F.
Nest_DrainRow:
        sta     a:ABS16(wRainDropAgainTemp2)
        lda     #$0000
        sta     a:ABS16(wRainDropAgainTemp3)
Nest_DrainRow_Loop:  lda     a:ABS16(wRainDropAgainTemp3)
        cmp     #$0040
        beq     Nest_DrainRow_Done
        tax
        ldy     a:ABS16(wRainDropAgainTemp2)
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$4E
        bne     Nest_DrainRow_BlackNot4E
        lda     #$08
        jsl     Rand_HW
        bra     Nest_DrainRow_SetBlack
Nest_DrainRow_BlackNot4E:  sec
        sbc     #$2F
Nest_DrainRow_SetBlack:  sta     a:ABS16(wBlackNestTerrain),x
        lda     a:ABS16(wRedNestTerrain),x
        cmp     #$4E
        bne     Nest_DrainRow_RedNot4E
        lda     #$08
        jsl     Rand_HW
        bra     Nest_DrainRow_SetRed
Nest_DrainRow_RedNot4E:  sec
        sbc     #$2F
Nest_DrainRow_SetRed:  sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        ldx     a:ABS16(wRainDropAgainTemp3)
        ldy     a:ABS16(wRainDropAgainTemp2)
        lda     #$0002
        ldx     a:ABS16(wRainDropAgainTemp3)
        ldy     a:ABS16(wRainDropAgainTemp2)
        lda     #$0003
        inc     a:ABS16(wRainDropAgainTemp3)
        bra     Nest_DrainRow_Loop
Nest_DrainRow_Done:  rtl
