; engine/hazards/snails.asm -- snails

; Snail terrain tile ($70-$73) by heading.
SnailTileByHeading:
        .word   $0072, $0073, $0071, $0070, $0072, $0073, $0071, $0070
; Places the 3 snails on random open ground (< $10): wSnailX/Y, wSnailHeading, wSnailSavedTile.
Snail_SpawnAll:
        lda     #$0002
        sta     a:ABS16(wSnailSpawnIndex)
@spawn_loop:  lda     a:ABS16(wSnailSpawnIndex)
        bmi     @done
        lda     #$0080
        jsl     ::Bank02::Rand
        sta     a:ABS16(wSnailSpawnX)
        lda     #$0040
        jsl     ::Bank02::Rand
        sta     a:ABS16(wSnailSpawnY)
        tay
        ldx     a:ABS16(wSnailSpawnX)
        jsl     ::Bank02::MapIndex128
        stx     a:ABS16(wSnailSpawnTempMapIdx)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wSnailSpawnTempTile)
        cmp     #$0010
        bcs     @try_again
        lda     a:ABS16(wSnailSpawnIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailSpawnX)
        sta     a:ABS16(wSnailX),x
        lda     a:ABS16(wSnailSpawnY)
        sta     a:ABS16(wSnailY),x
        lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wSnailHeading),x
        lda     a:ABS16(wSnailSpawnTempTile)
        sta     a:ABS16(wSnailSavedTile),x
        lda     a:ABS16(wSnailHeading),x
        asl     a
        tax
        lda     f:SnailTileByHeading,x
        ldx     a:ABS16(wSnailSpawnTempMapIdx)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        dec     a:ABS16(wSnailSpawnIndex)
@try_again:  bra     @spawn_loop
@done:  rtl
; Each snail, 1/4 per tick: may turn +-1, then steps onto open ground, restoring wSnailSavedTile behind it.
; Does not touch scent (manual is wrong).
Snail_MoveAll:
        lda     #$0000
        sta     a:ABS16(wSnailMoveAllIndex)
@snail_loop:  lda     a:ABS16(wSnailMoveAllIndex)
        cmp     #$0003
        bne     @check_move
        jmp     @done

; ----------------------------------------------------------------------------
@check_move:  lda     #$0004
        jsl     ::Bank02::Rand
        beq     @maybe_turn
        jmp     @next_snail

; ----------------------------------------------------------------------------
@maybe_turn:  lda     #$0004
        jsl     ::Bank02::Rand
        beq     @step
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     #$0003
        jsl     ::Bank02::Rand
        clc
        adc     a:ABS16(wSnailHeading),x
        dec     a
        and     #$0007
        sta     a:ABS16(wSnailHeading),x
        lda     a:ABS16(wSnailY),x
        tay
        lda     a:ABS16(wSnailX),x
        tax
        jsl     ::Bank02::MapIndex128
        txy
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailHeading),x
        asl     a
        tax
        lda     f:SnailTileByHeading,x
        tyx
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@step:  .a16
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailHeading),x
        sta     a:ABS16(wSnailMoveAllTempTile)
        lda     a:ABS16(wSnailX),x
        sta     a:ABS16(wSnailMoveAllTempX)
        lda     a:ABS16(wSnailY),x
        sta     a:ABS16(wSnailMoveAllTempY)
        lda     a:ABS16(wSnailMoveAllTempTile)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSnailMoveAllTempX)
        sta     a:ABS16(wSnailMoveAllTempX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSnailMoveAllTempY)
        sta     a:ABS16(wSnailMoveAllTempY)
        tay
        ldx     a:ABS16(wSnailMoveAllTempX)
        jsl     InMapBounds
        cmp     #$0000
        beq     @next_snail
        ldx     a:ABS16(wSnailMoveAllTempX)
        ldy     a:ABS16(wSnailMoveAllTempY)
        jsl     ::Bank02::MapIndex128
        stx     a:ABS16(wSnailMoveAllTempMapIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     #$0000
        bne     @next_snail
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wSnailMoveAllTempTile)
        cmp     #$0010
        bcs     @next_snail
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailY),x
        tay
        lda     a:ABS16(wSnailX),x
        tax
        jsl     ::Bank02::MapIndex128
        txy
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailSavedTile),x
        tyx
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wSnailMoveAllIndex)
        asl     a
        tax
        lda     a:ABS16(wSnailMoveAllTempTile)
        sta     a:ABS16(wSnailSavedTile),x
        lda     a:ABS16(wSnailMoveAllTempX)
        sta     a:ABS16(wSnailX),x
        lda     a:ABS16(wSnailMoveAllTempY)
        sta     a:ABS16(wSnailY),x
        lda     a:ABS16(wSnailHeading),x
        asl     a
        tax
        lda     f:SnailTileByHeading,x
        ldx     a:ABS16(wSnailMoveAllTempMapIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@next_snail:  .a16
        inc     a:ABS16(wSnailMoveAllIndex)
        jmp     @snail_loop

; ----------------------------------------------------------------------------
@done:  rtl
